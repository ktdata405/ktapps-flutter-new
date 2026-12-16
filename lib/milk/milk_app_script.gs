/**
 * Google Apps Script for Milk Tracking
 * Sheet Name: Dynamic based on month/year (e.g., "Jan 2024") or active sheet
 */

function doGet(e) {
  try {
    const sheetName = (e && e.parameter && e.parameter.sheetName) ? e.parameter.sheetName : 'Milk Data';
    const fetchAll = (e && e.parameter && e.parameter.fetchAll) === 'true';
    const datesOnly = (e && e.parameter && e.parameter.datesOnly) === 'true';

    const ss = SpreadsheetApp.getActiveSpreadsheet();

    if (fetchAll) {
      const sheets = ss.getSheets();
      let allData = [];
      sheets.forEach(s => {
        const name = s.getName();
        if (new RegExp('^[A-Za-z]{3}\\s+\\d{4}$').test(name)) {
          const rows = s.getDataRange().getValues();
          if (rows.length > 1) {
            for (let i = 1; i < rows.length; i++) {
              const r = rows[i];
              if (!r || r.length === 0 || r[1] === '' || r[1] === null) continue;
              allData.push({
                sheetName: name,
                date: String(r[1] || ''),
                morning: Number(r[2] || 0),
                evening: Number(r[3] || 0),
                unitPrice: Number(r[4] || 80),
                dailyCost: Number(r[5] || 0),
                advancePaid: Number(r[6] || 0),
                amountTaken: Number(r[7] || 0),
                remarks: String(r[8] || ''),
                status: String(r[9] || 'Unpaid'),
                stage: String(r[10] || 'completed'),
                timestamp: String(r[11] || '')
              });
            }
          }
        }
      });
      return createJsonResponse({ success: true, data: allData });
    }

    let sheet = ss.getSheetByName(sheetName);
    if (!sheet) {
      return createJsonResponse({ success: true, data: [], dates: [] });
    }

    const rows = sheet.getDataRange().getValues();
    if (rows.length <= 1) return createJsonResponse({ success: true, data: [], dates: [] });

    const list = [];
    const datesSet = new Set();

    for (let i = 1; i < rows.length; i++) {
      const r = rows[i];
      if (!r || r.length === 0 || r[1] === '' || r[1] === null) continue;
      const dateStr = String(r[1] || '').trim();
      if (dateStr) datesSet.add(dateStr);

      list.push({
        date: dateStr,
        morning: Number(r[2] || 0),
        evening: Number(r[3] || 0),
        unitPrice: Number(r[4] || 80),
        dailyCost: Number(r[5] || 0),
        advancePaid: Number(r[6] || 0),
        amountTaken: Number(r[7] || 0),
        remarks: String(r[8] || ''),
        status: String(r[9] || 'Unpaid'),
        stage: String(r[10] || 'completed'),
        timestamp: String(r[11] || '')
      });
    }

    if (datesOnly) {
      return createJsonResponse({ success: true, dates: Array.from(datesSet) });
    }

    return createJsonResponse({ success: true, data: list, dates: Array.from(datesSet) });
  } catch (error) {
    return createJsonResponse({ success: false, error: error.toString() });
  }
}

function doPost(e) {
  try {
    let contents = {};
    if (e && e.postData && e.postData.contents) {
      contents = JSON.parse(e.postData.contents);
    } else if (e && e.parameter) {
      contents = e.parameter;
    }

    const action = contents.action || 'add';
    const sheetName = contents.sheetName || getSheetNameFromDate(contents.date);

    if (action === 'markMonthPaid') {
      return markMonthPaid_(contents.sheetName, contents.status || 'Paid');
    } else if (action === 'bulkAdd') {
      return bulkAddMilkRows_(contents);
    } else {
      return addOrUpdateMilkRow_(contents, sheetName);
    }
  } catch (error) {
    return createJsonResponse({ success: false, error: error.toString() });
  }
}

function getSheetNameFromDate(dateStr) {
  if (!dateStr) {
    const now = new Date();
    return Utilities.formatDate(now, Session.getScriptTimeZone(), 'MMM yyyy');
  }
  const parts = dateStr.split('/');
  if (parts.length === 3) {
    return parts[1] + ' ' + parts[2];
  }
  return Utilities.formatDate(new Date(), Session.getScriptTimeZone(), 'MMM yyyy');
}

function getOrCreateMilkSheet(sheetName) {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  let sheet = ss.getSheetByName(sheetName);
  if (!sheet) {
    sheet = ss.insertSheet(sheetName);
    sheet.appendRow([
      'S.No', 'Date', 'Morning', 'Evening', 'Unit Price', 'Daily Cost',
      'Advance Paid', 'Amount Taken', 'Remarks', 'Status', 'Stage', 'Timestamp'
    ]);
    sheet.getRange(1, 1, 1, 12).setFontWeight('bold').setBackground('#4F46E5').setFontColor('#FFFFFF');
  }
  return sheet;
}

function addOrUpdateMilkRow_(data, sheetName) {
  const sheet = getOrCreateMilkSheet(sheetName);
  const rows = sheet.getDataRange().getValues();
  const targetDate = String(data.date || '').trim();

  const morning = Number(data.morning || 0);
  const evening = Number(data.evening || 0);
  const unitPrice = Number(data.unitPrice || 80);
  const dailyCost = Number(data.dailyCost || (morning + evening) * unitPrice);
  const advancePaid = Number(data.advancePaid || 0);
  const amountTaken = Number(data.amountTaken || 0);
  const remarks = data.remarks || '';
  const stage = data.stage || 'completed';
  const status = data.status || 'Unpaid';
  const timestamp = new Date().toISOString();

  for (let i = 1; i < rows.length; i++) {
    if (String(rows[i][1]).trim() === targetDate) {
      const rowIndex = i + 1;
      const sNo = rows[i][0] || String(i);
      sheet.getRange(rowIndex, 1, 1, 12).setValues([[
        sNo, targetDate, morning, evening, unitPrice, dailyCost,
        advancePaid, amountTaken, remarks, rows[i][9] || status, stage, timestamp
      ]]);
      return createJsonResponse({ success: true, message: 'Milk record updated successfully' });
    }
  }

  const sNo = String(rows.length);
  sheet.appendRow([
    sNo, targetDate, morning, evening, unitPrice, dailyCost,
    advancePaid, amountTaken, remarks, status, stage, timestamp
  ]);
  return createJsonResponse({ success: true, message: 'Milk record added successfully' });
}

function bulkAddMilkRows_(data) {
  const records = data.records || [];
  if (!records.length) {
    return createJsonResponse({ success: false, error: 'No records provided for bulk add' });
  }

  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const timestamp = new Date().toISOString();

  records.forEach(rec => {
    const sheetName = getSheetNameFromDate(rec.date);
    const sheet = getOrCreateMilkSheet(sheetName);
    const rows = sheet.getDataRange().getValues();
    const targetDate = String(rec.date || '').trim();

    const morning = Number(rec.morning || 0);
    const evening = Number(rec.evening || 0);
    const unitPrice = Number(rec.unitPrice || 80);
    const dailyCost = Number(rec.dailyCost || (morning + evening) * unitPrice);
    const advancePaid = Number(rec.advancePaid || 0);
    const amountTaken = Number(rec.amountTaken || 0);
    const remarks = rec.remarks || '';
    const stage = rec.stage || 'completed';
    const status = rec.status || 'Unpaid';

    let found = false;
    for (let i = 1; i < rows.length; i++) {
      if (String(rows[i][1]).trim() === targetDate) {
        const rowIndex = i + 1;
        const sNo = rows[i][0] || String(i);
        sheet.getRange(rowIndex, 1, 1, 12).setValues([[
          sNo, targetDate, morning, evening, unitPrice, dailyCost,
          advancePaid, amountTaken, remarks, rows[i][9] || status, stage, timestamp
        ]]);
        found = true;
        break;
      }
    }

    if (!found) {
      const sNo = String(sheet.getLastRow());
      sheet.appendRow([
        sNo, targetDate, morning, evening, unitPrice, dailyCost,
        advancePaid, amountTaken, remarks, status, stage, timestamp
      ]);
    }
  });

  return createJsonResponse({ success: true, message: 'Bulk milk records saved successfully' });
}

function markMonthPaid_(sheetName, status) {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const sheet = ss.getSheetByName(sheetName);
  if (!sheet) {
    return createJsonResponse({ success: false, error: 'Sheet not found' });
  }

  const range = sheet.getDataRange();
  const values = range.getValues();
  if (values.length <= 1) {
    return createJsonResponse({ success: true, message: 'No records to update' });
  }

  const statusColIdx = 9;
  for (let i = 1; i < values.length; i++) {
    sheet.getRange(i + 1, statusColIdx + 1).setValue(status);
  }

  return createJsonResponse({ success: true, message: 'Month marked as ' + status });
}

class _Dummy {} // dummy to satisfy parser if needed
function createJsonResponse(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}
