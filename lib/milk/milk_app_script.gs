/**
 * Google Apps Script for Milk Tracking
 * Exact Column Order: Date, Morning, Evening, UnitPrice, Remarks, Status, DailyCost, AdvancePaid, AmountTaken, Stage, PaymentAmount, PaymentMode, PaymentRemarks, PaymentDate
 */

function doGet(e) {
  try {
    const params = (e && e.parameter) ? e.parameter : {};
    const sheetName = params.sheetName || 'Milk Data';
    const fetchAll = params.fetchAll === 'true';
    const datesOnly = params.datesOnly === 'true';

    const ss = SpreadsheetApp.getActiveSpreadsheet();

    if (fetchAll) {
      const sheets = ss.getSheets();
      let allData = [];
      sheets.forEach(s => {
        const name = s.getName();
        const rows = s.getDataRange().getValues();
        if (rows.length > 1) {
          const headers = rows[0].map(h => String(h).trim().toLowerCase());
          for (let i = 1; i < rows.length; i++) {
            const r = rows[i];
            if (!r || r.length === 0) continue;
            const parsed = parseMilkRow(r, headers);
            if (!parsed.date) continue;
            allData.push({
              sheetName: name,
              ...parsed
            });
          }
        }
      });
      return createJsonResponse({ success: true, data: allData });
    }

    let sheet = ss.getSheetByName(sheetName) || ss.getActiveSheet();
    const rows = sheet.getDataRange().getValues();
    if (rows.length <= 1) return createJsonResponse({ success: true, data: [], dates: [] });

    const headers = rows[0].map(h => String(h).trim().toLowerCase());
    const list = [];
    const datesSet = new Set();

    for (let i = 1; i < rows.length; i++) {
      const r = rows[i];
      if (!r || r.length === 0) continue;
      const parsed = parseMilkRow(r, headers);
      if (!parsed.date) continue;

      datesSet.add(parsed.date);
      list.push(parsed);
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

const MILK_HEADERS = [
  'Date', 'Morning', 'Evening', 'UnitPrice', 'Remarks', 'Status',
  'DailyCost', 'AdvancePaid', 'AmountTaken', 'Stage',
  'PaymentAmount', 'PaymentMode', 'PaymentRemarks', 'PaymentDate'
];

function getOrCreateMilkSheet(sheetName) {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  let sheet = ss.getSheetByName(sheetName);
  if (!sheet) {
    sheet = ss.insertSheet(sheetName);
    sheet.appendRow(MILK_HEADERS);
    sheet.getRange(1, 1, 1, MILK_HEADERS.length).setFontWeight('bold').setBackground('#4F46E5').setFontColor('#FFFFFF');
  }
  return sheet;
}

function parseMilkRow(row, headers) {
  let date = '';
  let morning = 0;
  let evening = 0;
  let unitPrice = 80;
  let remarks = '';
  let status = 'Unpaid';
  let dailyCost = 0;
  let advancePaid = 0;
  let amountTaken = 0;
  let stage = 'completed';
  let paymentAmount = 0;
  let paymentMode = '';
  let paymentRemarks = '';
  let paymentDate = '';

  if (headers && headers.length > 0) {
    const getVal = (names) => {
      for (let n of names) {
        const idx = headers.indexOf(n.toLowerCase());
        if (idx !== -1 && row[idx] !== undefined && row[idx] !== '') {
          return row[idx];
        }
      }
      return null;
    };

    const dVal = getVal(['date']);
    if (dVal !== null) {
      date = formatCellDate(dVal);
    }
    morning = Number(getVal(['morning', 'morning (l)', 'mng']) || 0);
    evening = Number(getVal(['evening', 'evening (l)', 'eve']) || 0);
    unitPrice = Number(getVal(['unitprice', 'unit price', 'rate']) || 80);
    remarks = String(getVal(['remarks', 'remark', 'notes']) || '');
    status = String(getVal(['status']) || 'Unpaid');
    dailyCost = Number(getVal(['dailycost', 'daily cost', 'cost']) || (morning + evening) * unitPrice);
    advancePaid = Number(getVal(['advancepaid', 'advance paid']) || 0);
    amountTaken = Number(getVal(['amounttaken', 'amount taken']) || 0);
    stage = String(getVal(['stage']) || 'completed');
    paymentAmount = Number(getVal(['paymentamount', 'payment amount']) || 0);
    paymentMode = String(getVal(['paymentmode', 'payment mode']) || '');
    paymentRemarks = String(getVal(['paymentremarks', 'payment remarks']) || '');
    paymentDate = String(getVal(['paymentdate', 'payment date']) || '');
  }

  // Intelligent fallback for date inspection
  if (!date) {
    for (let c = 0; c < row.length; c++) {
      const val = row[c];
      if (val === '' || val === null) continue;
      if (val instanceof Date || (typeof val === 'string' && (val.includes('/') || val.includes('-') || val.includes('202')))) {
        date = formatCellDate(val);
        break;
      }
    }
  }

  // Fallback number inspection for morning/evening if 0
  if (morning === 0 && evening === 0) {
    const nums = [];
    for (let c = 0; c < row.length; c++) {
      const num = Number(row[c]);
      if (!isNaN(num) && num !== 0 && String(row[c]) !== date) {
        nums.push(num);
      }
    }
    if (nums.length > 0) {
      morning = nums[0] !== undefined ? nums[0] : 0;
      if (nums.length > 1) evening = nums[1];
    }
  }

  if (dailyCost === 0) {
    dailyCost = (morning + evening) * unitPrice;
  }

  return {
    date: date,
    morning: morning,
    evening: evening,
    unitPrice: unitPrice,
    remarks: remarks,
    status: status,
    dailyCost: dailyCost,
    advancePaid: advancePaid,
    amountTaken: amountTaken,
    stage: stage,
    paymentAmount: paymentAmount,
    paymentMode: paymentMode,
    paymentRemarks: paymentRemarks,
    paymentDate: paymentDate
  };
}

function formatCellDate(val) {
  if (val instanceof Date) {
    return Utilities.formatDate(val, Session.getScriptTimeZone(), 'dd/MMM/yyyy');
  }
  const str = String(val).trim();
  if (str.indexOf('/') !== -1 || str.indexOf('-') !== -1) {
    const parsed = new Date(str);
    if (!isNaN(parsed.getTime())) {
      return Utilities.formatDate(parsed, Session.getScriptTimeZone(), 'dd/MMM/yyyy');
    }
  }
  return str;
}

function addOrUpdateMilkRow_(data, sheetName) {
  const sheet = getOrCreateMilkSheet(sheetName);
  const rows = sheet.getDataRange().getValues();
  const targetDate = String(data.date || '').trim();

  const morning = Number(data.morning || 0);
  const evening = Number(data.evening || 0);
  const unitPrice = Number(data.unitPrice || 80);
  const remarks = data.remarks || '';
  const status = data.status || 'Unpaid';
  const dailyCost = Number(data.dailyCost || (morning + evening) * unitPrice);
  const advancePaid = Number(data.advancePaid || 0);
  const amountTaken = Number(data.amountTaken || 0);
  const stage = data.stage || 'completed';
  const paymentAmount = Number(data.paymentAmount || 0);
  const paymentMode = data.paymentMode || '';
  const paymentRemarks = data.paymentRemarks || '';
  const paymentDate = data.paymentDate || '';

  const rowValues = [
    targetDate, morning, evening, unitPrice, remarks, status,
    dailyCost, advancePaid, amountTaken, stage,
    paymentAmount, paymentMode, paymentRemarks, paymentDate
  ];

  for (let i = 1; i < rows.length; i++) {
    // Check Date column (index 0)
    if (String(rows[i][0]).trim() === targetDate) {
      const rowIndex = i + 1;
      sheet.getRange(rowIndex, 1, 1, MILK_HEADERS.length).setValues([rowValues]);
      return createJsonResponse({ success: true, message: 'Milk record updated successfully' });
    }
  }

  sheet.appendRow(rowValues);
  return createJsonResponse({ success: true, message: 'Milk record added successfully' });
}

function bulkAddMilkRows_(data) {
  const records = data.records || [];
  if (!records.length) {
    return createJsonResponse({ success: false, error: 'No records provided for bulk add' });
  }

  const ss = SpreadsheetApp.getActiveSpreadsheet();

  records.forEach(rec => {
    const sheetName = getSheetNameFromDate(rec.date);
    const sheet = getOrCreateMilkSheet(sheetName);
    const rows = sheet.getDataRange().getValues();
    const targetDate = String(rec.date || '').trim();

    const morning = Number(rec.morning || 0);
    const evening = Number(rec.evening || 0);
    const unitPrice = Number(rec.unitPrice || 80);
    const remarks = rec.remarks || '';
    const status = rec.status || 'Unpaid';
    const dailyCost = Number(rec.dailyCost || (morning + evening) * unitPrice);
    const advancePaid = Number(rec.advancePaid || 0);
    const amountTaken = Number(rec.amountTaken || 0);
    const stage = rec.stage || 'completed';
    const paymentAmount = Number(rec.paymentAmount || 0);
    const paymentMode = rec.paymentMode || '';
    const paymentRemarks = rec.paymentRemarks || '';
    const paymentDate = rec.paymentDate || '';

    const rowValues = [
      targetDate, morning, evening, unitPrice, remarks, status,
      dailyCost, advancePaid, amountTaken, stage,
      paymentAmount, paymentMode, paymentRemarks, paymentDate
    ];

    let found = false;
    for (let i = 1; i < rows.length; i++) {
      if (String(rows[i][0]).trim() === targetDate) {
        const rowIndex = i + 1;
        sheet.getRange(rowIndex, 1, 1, MILK_HEADERS.length).setValues([rowValues]);
        found = true;
        break;
      }
    }

    if (!found) {
      sheet.appendRow(rowValues);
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

  const statusColIdx = 5; // Status is 6th column (0-indexed 5)
  for (let i = 1; i < values.length; i++) {
    sheet.getRange(i + 1, statusColIdx + 1).setValue(status);
  }

  return createJsonResponse({ success: true, message: 'Month marked as ' + status });
}

class _Dummy {}
function createJsonResponse(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}
