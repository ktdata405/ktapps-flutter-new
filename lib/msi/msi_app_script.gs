/**
 * Google Apps Script for MSI (Monthly Savings Investment)
 * - Adds NSC column under Govt Schemes ('nsc_account')
 * - Edit functionality: checks if record for Month and Year (and User) exists; updates if existing, else saves new.
 */

function doGet(e) {
  try {
    const action = (e && e.parameter && e.parameter.action) ? e.parameter.action : 'getReport';
    if (action === 'getReport') {
      return json(getReport_());
    } else if (action === 'getData') {
      return json(getData_(e.parameter));
    }
    return json({ success: false, message: 'Unknown action' });
  } catch (err) {
    return json({ success: false, error: err.toString() });
  }
}

function doPost(e) {
  try {
    let data = {};
    if (e && e.postData && e.postData.contents) {
      data = JSON.parse(e.postData.contents);
    } else if (e && e.parameter) {
      data = e.parameter;
    }
    const action = data.action || 'add';
    if (action === 'add' || action === 'update' || data.month) {
      return json(upsertMsiRecord_(data));
    }
    return json({ success: false, message: 'Unknown action' });
  } catch (err) {
    return json({ success: false, error: err.toString() });
  }
}

function getActiveSheet_() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  // Keeps your active sheet or 'MSI Prod' as is without renaming or forcing new sheets
  let sh = ss.getSheetByName('MSI Prod') || ss.getActiveSheet();
  return sh;
}

function ensureHeaders_(sh, requiredHeaders) {
  if (sh.getLastRow() === 0) {
    sh.appendRow(requiredHeaders);
    return;
  }
  const headers = sh.getRange(1, 1, 1, Math.max(sh.getLastColumn(), 1)).getValues()[0].map(String);
  const missing = requiredHeaders.filter(function(h) {
    return headers.indexOf(h) === -1 && headers.indexOf(h.toLowerCase()) === -1;
  });
  if (missing.length > 0) {
    sh.getRange(1, headers.length + 1, 1, missing.length).setValues([missing]);
  }
}

const REQUIRED_HEADERS = [
  'id', 'month', 'year', 'user_select', 'timestamp',
  'coin_quantum_liquid', 'coin_navi_nifty', 'coin_invesco_small', 'coin_axis_nifty',
  'coin_birla_nifty', 'coin_dsp_nifty', 'coin_edelweiss_bond', 'coin_canara_small',
  'coin_quant_small', 'coin_birla_psu', 'coin_power_grid',
  'nps_tier1', 'nps_tier2', 'ssa_account', 'ppf_account', 'nsc_account',
  'nj_dsp_midcap', 'nj_axis_midcap', 'nj_invesco_midcap', 'nj_kotak_emerging', 'nj_nippon_growth',
  'ind_jio_flexi', 'ind_bandhan_small', 'ind_ntpc_green'
];

function getReport_() {
  const sh = getActiveSheet_();
  const rows = sh.getDataRange().getValues();
  if (rows.length <= 1) return { success: true, data: [] };

  const headers = rows[0].map(function(h) { return String(h).trim(); });
  const data = [];
  for (let i = 1; i < rows.length; i++) {
    const r = rows[i];
    const obj = {};
    for (let j = 0; j < headers.length; j++) {
      if (headers[j]) obj[headers[j]] = r[j];
    }
    data.push(obj);
  }
  return { success: true, data: data };
}

function getData_(p) {
  const month = String(p.month || '').trim().toLowerCase();
  const year = String(p.year || '').trim();
  const user = String(p.user || p.user_select || '').trim().toLowerCase();

  const sh = getActiveSheet_();
  const rows = sh.getDataRange().getValues();
  if (rows.length <= 1) return { success: true, record: {} };

  const headers = rows[0].map(function(h) { return String(h).trim().toLowerCase(); });
  const mIdx = headers.indexOf('month');
  const yIdx = headers.indexOf('year');
  const uIdx = headers.indexOf('user_select') !== -1 ? headers.indexOf('user_select') : headers.indexOf('user');

  for (let i = 1; i < rows.length; i++) {
    const r = rows[i];
    const rMonth = mIdx !== -1 ? String(r[mIdx]).trim().toLowerCase() : '';
    const rYear = yIdx !== -1 ? String(r[yIdx]).trim() : '';
    const rUser = uIdx !== -1 ? String(r[uIdx]).trim().toLowerCase() : '';

    if (rMonth === month && rYear === year && (user === '' || rUser === user)) {
      const origHeaders = rows[0].map(function(h) { return String(h).trim(); });
      const obj = {};
      for (let j = 0; j < origHeaders.length; j++) {
        if (origHeaders[j]) obj[origHeaders[j]] = r[j];
      }
      return { success: true, record: obj };
    }
  }
  return { success: true, record: {} };
}

function upsertMsiRecord_(p) {
  const sh = getActiveSheet_();
  ensureHeaders_(sh, REQUIRED_HEADERS);

  const rows = sh.getDataRange().getValues();
  const headers = rows.length > 0 ? rows[0].map(function(h) { return String(h).trim(); }) : REQUIRED_HEADERS;
  const lowerHeaders = headers.map(function(h) { return h.toLowerCase(); });

  const month = String(p.month || '').trim().toLowerCase();
  const year = String(p.year || '').trim();
  const user = String(p.user_select || p.user || '').trim().toLowerCase();

  const mIdx = lowerHeaders.indexOf('month');
  const yIdx = lowerHeaders.indexOf('year');
  const uIdx = lowerHeaders.indexOf('user_select') !== -1 ? lowerHeaders.indexOf('user_select') : lowerHeaders.indexOf('user');

  let targetRowIndex = -1;
  if (mIdx !== -1 && yIdx !== -1 && rows.length > 1) {
    for (let i = 1; i < rows.length; i++) {
      const rMonth = String(rows[i][mIdx]).trim().toLowerCase();
      const rYear = String(rows[i][yIdx]).trim();
      const rUser = uIdx !== -1 ? String(rows[i][uIdx]).trim().toLowerCase() : '';

      if (rMonth === month && rYear === year && (user === '' || rUser === user)) {
        targetRowIndex = i + 1; // 1-based row index
        break;
      }
    }
  }

  const timestamp = new Date().toISOString();
  const idColIdx = lowerHeaders.indexOf('id');
  const existingId = (targetRowIndex !== -1 && idColIdx !== -1) ? rows[targetRowIndex - 1][idColIdx] : '';
  const id = existingId ? String(existingId) : String(new Date().getTime());

  const rowValues = headers.map(function(h) {
    const lowH = h.toLowerCase();
    if (lowH === 'id') return id;
    if (lowH === 'month') return p.month || '';
    if (lowH === 'year') return year;
    if (lowH === 'user_select' || lowH === 'user') return p.user_select || p.user || '';
    if (lowH === 'timestamp') return timestamp;

    let val = p[h] !== undefined ? p[h] : p[lowH];
    if (lowH === 'nsc_account' && val === undefined) val = p['nsc'];
    if (lowH === 'ppf_account' && val === undefined) val = p['ppf'];
    if (lowH === 'ssa_account' && val === undefined) val = p['ssa'];

    return val !== undefined && val !== '' ? Number(val) || val : 0;
  });

  if (targetRowIndex !== -1) {
    sh.getRange(targetRowIndex, 1, 1, rowValues.length).setValues([rowValues]);
    return { success: true, message: 'Record updated successfully', id: id };
  } else {
    sh.appendRow(rowValues);
    return { success: true, message: 'Record saved successfully', id: id };
  }
}

function json(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}
