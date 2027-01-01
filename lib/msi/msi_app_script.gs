/**
 * Google Apps Script for MSI (Monthly Savings Investment)
 * - Adds NSC column under Govt Schemes ('nsc_account') right after PPF if missing.
 * - Supports XIRR configuration sheet ('MSI XIRR') for Funds, Stocks, and Govt Schemes.
 * - Supports 'MSI Prod' for Kalyan and 'Latha MSI Prod' for Latha.
 * - Consolidated reporting combining both sheets.
 * - Edit functionality: checks if record for Month and Year and User exists; updates if existing, else saves new.
 */

function doGet(e) {
  try {
    const p = (e && e.parameter) || {};
    const action = p.action || (p.month ? 'add' : 'getReport');
    if (action === 'getReport') {
      return json(getReport_());
    } else if (action === 'getData') {
      return json(getData_(p));
    } else if (action === 'getXirr') {
      return json(getXirr_());
    } else if (action === 'add' || action === 'update' || p.month) {
      return json(upsertMsiRecord_(p));
    }
    return json({ success: false, message: 'Unknown action: ' + action });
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
    if (action === 'saveXirr') {
      return json(saveXirr_(data));
    } else if (action === 'add' || action === 'update' || data.month) {
      return json(upsertMsiRecord_(data));
    }
    return json({ success: false, message: 'Unknown action' });
  } catch (err) {
    return json({ success: false, error: err.toString() });
  }
}

function getSheetForUser_(user) {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const u = String(user || '').trim().toLowerCase();
  if (u === 'latha' || u === 'layan') {
    let sh = ss.getSheetByName('Latha MSI Prod');
    if (!sh) {
      sh = ss.insertSheet('Latha MSI Prod');
    }
    return sh;
  } else {
    let sh = ss.getSheetByName('MSI Prod') || ss.getActiveSheet();
    return sh;
  }
}

function getXirrSheet_() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  let sh = ss.getSheetByName('MSI XIRR');
  if (!sh) {
    sh = ss.insertSheet('MSI XIRR');
    sh.appendRow(['key', 'name', 'category', 'xirr', 'updatedAt']);
    sh.getRange(1, 1, 1, 5).setFontWeight('bold').setBackground('#4F46E5').setFontColor('#FFFFFF');
    sh.setFrozenRows(1);
  }
  return sh;
}

function getXirr_() {
  const sh = getXirrSheet_();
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

function saveXirr_(p) {
  const sh = getXirrSheet_();
  let items = p.items;
  if (typeof items === 'string') {
    try { items = JSON.parse(items); } catch(e) { items = []; }
  }
  if (!Array.isArray(items)) {
    throw new Error('Invalid XIRR items payload');
  }
  const rows = sh.getDataRange().getValues();
  const timestamp = new Date().toISOString();

  items.forEach(function(item) {
    const key = String(item.key || '').trim();
    const name = String(item.name || '').trim();
    const category = String(item.category || '').trim();
    const xirr = Number(item.xirr || 0);

    let foundRow = -1;
    for (let i = 1; i < rows.length; i++) {
      if (String(rows[i][0]).trim() === key) {
        foundRow = i + 1;
        break;
      }
    }
    const rowValues = [key, name, category, xirr, timestamp];
    if (foundRow !== -1) {
      sh.getRange(foundRow, 1, 1, rowValues.length).setValues([rowValues]);
    } else {
      sh.appendRow(rowValues);
    }
  });
  return { success: true, message: 'XIRR saved successfully' };
}

function ensureHeaders_(sh, requiredHeaders) {
  if (sh.getLastRow() === 0) {
    sh.appendRow(requiredHeaders);
    return;
  }
  const headers = sh.getRange(1, 1, 1, Math.max(sh.getLastColumn(), 1)).getValues()[0].map(String);
  const lowerHeaders = headers.map(function(h) { return h.toLowerCase().trim(); });

  const hasNsc = lowerHeaders.some(function(h) {
    return h === 'nsc' || h === 'nsc_account' || h.indexOf('national savings certificate') !== -1;
  });

  if (!hasNsc) {
    let ppfIndex = -1;
    for (let i = 0; i < lowerHeaders.length; i++) {
      if (lowerHeaders[i] === 'ppf' || lowerHeaders[i] === 'ppf_account') {
        ppfIndex = i + 1; // 1-based column index
        break;
      }
    }
    if (ppfIndex !== -1) {
      sh.insertColumnAfter(ppfIndex);
      sh.getRange(1, ppfIndex + 1).setValue('nsc_account');
      sh.getRange(1, ppfIndex + 1).setFontWeight('bold');
    } else {
      const missing = requiredHeaders.filter(function(h) {
        return headers.indexOf(h) === -1 && headers.indexOf(h.toLowerCase()) === -1;
      });
      if (missing.length > 0) {
        sh.getRange(1, headers.length + 1, 1, missing.length).setValues([missing]);
      }
    }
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
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const data = [];

  // 1. MSI Prod (Kalyan)
  let shK = ss.getSheetByName('MSI Prod') || ss.getActiveSheet();
  if (shK && shK.getLastRow() > 1) {
    const rowsK = shK.getDataRange().getValues();
    const headersK = rowsK[0].map(function(h) { return String(h).trim(); });
    for (let i = 1; i < rowsK.length; i++) {
      const r = rowsK[i];
      const obj = {};
      for (let j = 0; j < headersK.length; j++) {
        if (headersK[j]) obj[headersK[j]] = r[j];
      }
      if (!obj['user_select'] && !obj['user']) {
        obj['user_select'] = 'Kalyan';
      }
      data.push(obj);
    }
  }

  // 2. Latha MSI Prod (Latha)
  let shL = ss.getSheetByName('Latha MSI Prod');
  if (shL && shL.getLastRow() > 1) {
    const rowsL = shL.getDataRange().getValues();
    const headersL = rowsL[0].map(function(h) { return String(h).trim(); });
    for (let i = 1; i < rowsL.length; i++) {
      const r = rowsL[i];
      const obj = {};
      for (let j = 0; j < headersL.length; j++) {
        if (headersL[j]) obj[headersL[j]] = r[j];
      }
      if (!obj['user_select'] && !obj['user']) {
        obj['user_select'] = 'Latha';
      }
      data.push(obj);
    }
  }

  return { success: true, data: data };
}

function getData_(p) {
  const month = String(p.month || '').trim().toLowerCase();
  const year = String(p.year || '').trim();
  const user = String(p.user || p.user_select || '').trim().toLowerCase();

  const sh = getSheetForUser_(user);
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

    if (rMonth === month && rYear === year && (user === '' || rUser === user || (user === 'latha' && rUser === 'layan') || (user === 'layan' && rUser === 'latha'))) {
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
  const user = String(p.user_select || p.user || '').trim().toLowerCase();
  const sh = getSheetForUser_(user);
  ensureHeaders_(sh, REQUIRED_HEADERS);

  const rows = sh.getDataRange().getValues();
  const headers = rows.length > 0 ? rows[0].map(function(h) { return String(h).trim(); }) : REQUIRED_HEADERS;
  const lowerHeaders = headers.map(function(h) { return h.toLowerCase(); });

  const month = String(p.month || '').trim().toLowerCase();
  const year = String(p.year || '').trim();
  const rUserVal = String(p.user_select || p.user || '').trim().toLowerCase();

  const mIdx = lowerHeaders.indexOf('month');
  const yIdx = lowerHeaders.indexOf('year');
  const uIdx = lowerHeaders.indexOf('user_select') !== -1 ? lowerHeaders.indexOf('user_select') : lowerHeaders.indexOf('user');

  let targetRowIndex = -1;
  if (mIdx !== -1 && yIdx !== -1 && rows.length > 1) {
    for (let i = 1; i < rows.length; i++) {
      const rMonth = String(rows[i][mIdx]).trim().toLowerCase();
      const rYear = String(rows[i][yIdx]).trim();
      const rUser = uIdx !== -1 ? String(rows[i][uIdx]).trim().toLowerCase() : '';

      if (rMonth === month && rYear === year && (rUserVal === '' || rUser === rUserVal || rUser === '')) {
        targetRowIndex = i + 1; // 1-based row index
        break;
      }
    }
  }

  const timestamp = new Date().toISOString();
  const idColIdx = lowerHeaders.indexOf('id');
  const existingId = (targetRowIndex !== -1 && idColIdx !== -1) ? rows[targetRowIndex - 1][idColIdx] : '';
  const id = existingId ? String(existingId) : String(new Date().getTime());

  const headerMapping = {
    'quantum liquid debt fund max -10%': 'coin_quantum_liquid',
    'navi nifty 50 index funds': 'coin_navi_nifty',
    'invesco india small cap fund': 'coin_invesco_small',
    'axis nifty 100 index fund': 'coin_axis_nifty',
    'aditya birla sun life nifty 50 index': 'coin_birla_nifty',
    'dsp nifty 50 index fund': 'coin_dsp_nifty',
    'edelweiss bharat bond fof - apr 2031': 'coin_edelweiss_bond',
    'canara robeco small cap fund direct': 'coin_canara_small',
    'quant small cap fund direct plan[lum-sum]': 'coin_quant_small',
    'aditya birla sun life psu equity direct[lum-sum]': 'coin_birla_psu',
    'power grid corp(stock)': 'coin_power_grid',
    'nps tier - 1': 'nps_tier1',
    'nps tier - 2': 'nps_tier2',
    'sukanya samriddhi account (ssa)': 'ssa_account',
    'ppf': 'ppf_account',
    'nsc': 'nsc_account',
    'national savings certificate (nsc)': 'nsc_account',
    'dsp midcap': 'nj_dsp_midcap',
    'axis midcap': 'nj_axis_midcap',
    'invesco midcap': 'nj_invesco_midcap',
    'kotak emerging': 'nj_kotak_emerging',
    'nippon growth': 'nj_nippon_growth',
    'jioblackrock flexi cap fund': 'ind_jio_flexi',
    'bandhan small cap fund': 'ind_bandhan_small',
    'ntpc green stock': 'ind_ntpc_green'
  };

  const rowValues = headers.map(function(h) {
    const lowH = h.toLowerCase();
    if (lowH === 'id') return id;
    if (lowH === 'month') return p.month || '';
    if (lowH === 'year') return year;
    if (lowH === 'user_select' || lowH === 'user') return p.user_select || p.user || '';
    if (lowH === 'timestamp') return timestamp;

    const mappedKey = headerMapping[lowH] || lowH;
    let val = p[h];
    if (val === undefined) val = p[lowH];
    if (val === undefined) val = p[mappedKey];
    if (val === undefined) {
      for (var k in p) {
        if (k.toLowerCase() === lowH || k.toLowerCase() === mappedKey) {
          val = p[k];
          break;
        }
      }
    }

    if (lowH === 'nsc_account' && (val === undefined || val === '')) val = p['nsc'];
    if (lowH === 'ppf_account' && (val === undefined || val === '')) val = p['ppf'];
    if (lowH === 'ssa_account' && (val === undefined || val === '')) val = p['ssa'];

    return val !== undefined && val !== '' && val !== null ? Number(val) || val : 0;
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
