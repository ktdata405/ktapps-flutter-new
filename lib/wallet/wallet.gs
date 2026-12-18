/*
Google Apps Script for wallet module.
Stores records in 3 individual sheets in one spreadsheet file:
Bank (credential), IDs (id_card), Cards (card).
*/

const LEGACY_SHEET_NAME = 'Wallet-Prod';
const SHEET_CONFIG = {
  credential: {
    sheetName: 'Bank',
    headers: [
      'id', 'owner', 'type', 'title', 'creds', 'savedAt',
      'credBankName', 'credUsername', 'credLoginPassword', 'credTPassOrPin',
      'credAppLoginPin', 'credAppTPin', 'credCardPin', 'credChannel', 'acStatus',
      'credLoginPasswordEnc', 'credTPassOrPinEnc', 'credAppLoginPinEnc', 'credAppTPinEnc', 'credCardPinEnc'
    ]
  },
  id_card: {
    sheetName: 'IDs',
    headers: [
      'id', 'owner', 'type', 'title', 'creds', 'savedAt',
      'idType', 'idNumber', 'idName', 'validFrom', 'validTo'
    ]
  },
  card: {
    sheetName: 'Cards',
    headers: [
      'id', 'owner', 'type', 'creds', 'savedAt',
      'cardLabel', 'cardNumber', 'cardExpiry', 'cardCvv', 'cardHolder'
    ]
  }
};

function doGet(e) {
  const action = (e.parameter.action || '').trim();
  if (action === 'addWalletEntry') return json(addWalletEntry_(e.parameter));
  if (action === 'updateWalletEntry') return json(updateWalletEntry_(e.parameter));
  if (action === 'listWalletEntries') return json(listWalletEntries_());
  if (action === 'deleteWalletEntry') return json(deleteWalletEntry_(e.parameter.id));
  return json({ success: false, message: 'Unknown action' });
}

function maskPassword_(pass) {
  if (!pass || typeof pass !== 'string') return '';
  const s = pass.trim();
  if (s.length <= 4) {
    return '****';
  }
  const first2 = s.substring(0, 2);
  const last2 = s.substring(s.length - 2);
  return first2 + '****' + last2;
}

function encodeBase64_(str) {
  if (!str) return '';
  try {
    return Utilities.base64Encode(String(str), Utilities.Charset.UTF_8);
  } catch (e) {
    return '';
  }
}

function decodeBase64_(encoded) {
  if (!encoded) return '';
  try {
    const decodedBytes = Utilities.base64Decode(String(encoded), Utilities.Charset.UTF_8);
    return Utilities.newBlob(decodedBytes).getDataAsString();
  } catch (e) {
    return String(encoded);
  }
}

function updateWalletEntry_(p) {
  const id = String(p.id || '').trim();
  if (!id) return { success: false, message: 'Missing id' };
  deleteWalletEntry_(id);
  return addWalletEntry_(p);
}

function addWalletEntry_(p) {
  const type = String(p.type || '').trim();
  const config = SHEET_CONFIG[type];
  if (!config) return { success: false, message: 'Invalid type' };

  const sh = getOrCreateSheet_(config.sheetName, config.headers);
  const sheetHeaders = sh.getRange(1, 1, 1, sh.getLastColumn()).getValues()[0];
  const idx = indexMap_(sheetHeaders);
  const id = String(p.id || new Date().getTime());
  const row = new Array(sheetHeaders.length).fill('');

  setAt_(row, idx.id, id);
  setAt_(row, idx.owner, p.owner || '');
  setAt_(row, idx.type, type);
  setAt_(row, idx.savedAt, p.savedAt || new Date().toISOString());

  if (type === 'credential') {
    const rawPassword = p.credLoginPassword || '';
    const rawTPass = p.credTPassOrPin || '';
    const rawAppPin = p.credAppLoginPin || '';
    const rawAppTPin = p.credAppTPin || '';
    const rawCardPin = p.credCardPin || '';
    const statusVal = p.acStatus || p.credStatus || 'Active';

    setAt_(row, idx.title, p.title || p.credBankName || '');
    setAt_(row, idx.creds, p.creds || p.textValue || ('Username: ' + (p.credUsername || '') + ' | Channel: ' + (p.credChannel || 'Both') + ' | Status: ' + statusVal));
    setAt_(row, idx.credBankName, p.credBankName || p.title || '');
    setAt_(row, idx.credUsername, p.credUsername || '');

    // Store masked in main sheet columns
    setAt_(row, idx.credLoginPassword, maskPassword_(rawPassword));
    setAt_(row, idx.credTPassOrPin, maskPassword_(rawTPass));
    setAt_(row, idx.credAppLoginPin, maskPassword_(rawAppPin));
    setAt_(row, idx.credAppTPin, maskPassword_(rawAppTPin));
    setAt_(row, idx.credCardPin, maskPassword_(rawCardPin));

    setAt_(row, idx.credChannel, p.credChannel || '');
    setAt_(row, idx.acStatus, statusVal);

    // Store Base64 encoded raw values in secure columns
    setAt_(row, idx.credLoginPasswordEnc, encodeBase64_(rawPassword));
    setAt_(row, idx.credTPassOrPinEnc, encodeBase64_(rawTPass));
    setAt_(row, idx.credAppLoginPinEnc, encodeBase64_(rawAppPin));
    setAt_(row, idx.credAppTPinEnc, encodeBase64_(rawAppTPin));
    setAt_(row, idx.credCardPinEnc, encodeBase64_(rawCardPin));
  } else if (type === 'id_card') {
    setAt_(row, idx.title, p.title || p.idType || '');
    setAt_(row, idx.creds, p.creds || p.textValue || '');
    setAt_(row, idx.idType, p.idType || '');
    setAt_(row, idx.idNumber, p.idNumber || '');
    setAt_(row, idx.idName, p.idName || '');
    setAt_(row, idx.validFrom, p.validFrom || '');
    setAt_(row, idx.validTo, p.validTo || '');
  } else if (type === 'card') {
    setAt_(row, idx.title, p.title || p.cardLabel || '');
    setAt_(row, idx.creds, p.creds || p.textValue || '');
    setAt_(row, idx.cardLabel, p.cardLabel || p.title || '');
    setAt_(row, idx.cardNumber, p.cardNumber || '');
    setAt_(row, idx.cardExpiry, p.cardExpiry || '');
    setAt_(row, idx.cardCvv, p.cardCvv || '');
    setAt_(row, idx.cardHolder, p.cardHolder || '');
  }

  sh.appendRow(row);
  return { success: true, id: id };
}

function listWalletEntries_() {
  const rows = [];

  Object.keys(SHEET_CONFIG).forEach(function(type) {
    const cfg = SHEET_CONFIG[type];
    const sh = getOrCreateSheet_(cfg.sheetName, cfg.headers);
    rows.push.apply(rows, mapSheetRows_(sh));
  });

  // Keep existing data visible if legacy single-sheet data exists.
  const legacy = SpreadsheetApp.getActiveSpreadsheet().getSheetByName(LEGACY_SHEET_NAME);
  if (legacy) rows.push.apply(rows, mapSheetRows_(legacy));

  rows.sort(function(a, b) {
    return String(b.savedAt || '').localeCompare(String(a.savedAt || ''));
  });

  return { success: true, data: rows };
}

function deleteWalletEntry_(id) {
  if (!id) return { success: false, message: 'Missing id' };

  const sheetNames = [
    SHEET_CONFIG.credential.sheetName,
    SHEET_CONFIG.id_card.sheetName,
    SHEET_CONFIG.card.sheetName,
    LEGACY_SHEET_NAME
  ];

  for (let s = 0; s < sheetNames.length; s++) {
    const sh = SpreadsheetApp.getActiveSpreadsheet().getSheetByName(sheetNames[s]);
    if (!sh || sh.getLastRow() <= 1) continue;

    const values = sh.getDataRange().getValues();
    const idx = indexMap_(values[0]);
    const idCol = idx.id;
    if (idCol === undefined) continue;

    for (let i = 1; i < values.length; i++) {
      if (String(values[i][idCol]) === String(id)) {
        sh.deleteRow(i + 1);
        return { success: true };
      }
    }
  }

  return { success: false, message: 'Record not found' };
}

function getOrCreateSheet_(sheetName, headers) {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const sh = ss.getSheetByName(sheetName) || ss.insertSheet(sheetName);
  if (sh.getLastRow() === 0) sh.appendRow(headers);
  else ensureHeaders_(sh, headers);
  return sh;
}

function ensureHeaders_(sh, headers) {
  const existing = sh.getRange(1, 1, 1, sh.getLastColumn()).getValues()[0].map(String);
  const missing = headers.filter(function(h) { return existing.indexOf(h) === -1; });
  if (missing.length === 0) return;
  sh.getRange(1, existing.length + 1, 1, missing.length).setValues([missing]);
}

function mapSheetRows_(sh) {
  const values = sh.getDataRange().getValues();
  if (values.length <= 1) return [];
  const idx = indexMap_(values[0]);

  return values.slice(1).map(function(r) {
    const encPass = valueAt_(r, idx.credLoginPasswordEnc);
    const encTPass = valueAt_(r, idx.credTPassOrPinEnc);
    const encAppPin = valueAt_(r, idx.credAppLoginPinEnc);
    const encAppTPin = valueAt_(r, idx.credAppTPinEnc);
    const encCardPin = valueAt_(r, idx.credCardPinEnc);

    const rawPass = encPass !== '' ? decodeBase64_(encPass) : (valueAt_(r, idx.credLoginPasswordRaw) || valueAt_(r, idx.credLoginPassword));
    const rawTPass = encTPass !== '' ? decodeBase64_(encTPass) : (valueAt_(r, idx.credTPassOrPinRaw) || valueAt_(r, idx.credTPassOrPin));
    const rawAppPin = encAppPin !== '' ? decodeBase64_(encAppPin) : (valueAt_(r, idx.credAppLoginPinRaw) || valueAt_(r, idx.credAppLoginPin));
    const rawAppTPin = encAppTPin !== '' ? decodeBase64_(encAppTPin) : (valueAt_(r, idx.credAppTPinRaw) || valueAt_(r, idx.credAppTPin));
    const rawPin = encCardPin !== '' ? decodeBase64_(encCardPin) : (valueAt_(r, idx.credCardPinRaw) || valueAt_(r, idx.credCardPin));

    return {
      id: valueAt_(r, idx.id),
      owner: valueAt_(r, idx.owner),
      type: valueAt_(r, idx.type),
      title: valueAt_(r, idx.title),
      textValue: valueAt_(r, idx.creds) !== '' ? valueAt_(r, idx.creds) : valueAt_(r, idx.textValue),
      idType: valueAt_(r, idx.idType),
      idNumber: valueAt_(r, idx.idNumber),
      idName: valueAt_(r, idx.idName),
      validFrom: valueAt_(r, idx.validFrom),
      validTo: valueAt_(r, idx.validTo),
      cardLabel: valueAt_(r, idx.cardLabel),
      cardNumber: valueAt_(r, idx.cardNumber),
      cardExpiry: valueAt_(r, idx.cardExpiry),
      cardCvv: valueAt_(r, idx.cardCvv),
      cardHolder: valueAt_(r, idx.cardHolder),
      savedAt: valueAt_(r, idx.savedAt),
      credBankName: valueAt_(r, idx.credBankName),
      credUsername: valueAt_(r, idx.credUsername),
      credLoginPassword: rawPass,
      credTPassOrPin: rawTPass,
      credAppLoginPin: rawAppPin,
      credAppTPin: rawAppTPin,
      credChannel: valueAt_(r, idx.credChannel),
      credCardPin: rawPin,
      credStatus: valueAt_(r, idx.acStatus) !== '' ? valueAt_(r, idx.acStatus) : valueAt_(r, idx.credStatus)
    };
  });
}

function normalizeHeader_(name) {
  let s = String(name || '').toLowerCase();
  let res = '';
  for (let i = 0; i < s.length; i++) {
    const c = s.charAt(i);
    if (c !== ' ' && c !== '_' && c !== '-') {
      res += c;
    }
  }
  return res;
}

function indexMap_(headers) {
  const map = {};
  const headerList = (headers || []).map(function(h) { return String(h); });

  headerList.forEach(function(name, i) {
    map[name] = i;
    map[normalizeHeader_(name)] = i;
  });

  function findCol(aliases) {
    for (let a = 0; a < aliases.length; a++) {
      const normAlias = normalizeHeader_(aliases[a]);
      for (let h = 0; h < headerList.length; h++) {
        if (normalizeHeader_(headerList[h]) === normAlias) {
          return h;
        }
      }
    }
    return -1;
  }

  const standardProps = [
    'id', 'owner', 'type', 'title', 'creds', 'textValue', 'savedAt',
    'credBankName', 'credUsername', 'credLoginPassword', 'credTPassOrPin', 'credChannel', 'credCardPin', 'acStatus', 'credStatus',
    'credLoginPasswordRaw', 'credTPassOrPinRaw', 'credCardPinRaw',
    'credAppLoginPin', 'credAppTPin', 'credAppLoginPinRaw', 'credAppTPinRaw',
    'credLoginPasswordEnc', 'credTPassOrPinEnc', 'credAppLoginPinEnc', 'credAppTPinEnc', 'credCardPinEnc',
    'idType', 'idNumber', 'idName', 'validFrom', 'validTo',
    'cardLabel', 'cardNumber', 'cardExpiry', 'cardCvv', 'cardHolder'
  ];

  standardProps.forEach(function(prop) {
    let aliases = [prop];
    if (prop === 'creds') aliases = ['creds', 'textValue', 'notes'];
    else if (prop === 'credBankName') aliases = ['credBankName', 'bankName', 'bank', 'title'];
    else if (prop === 'credUsername') aliases = ['credUsername', 'username', 'user', 'login'];
    else if (prop === 'credLoginPassword') aliases = ['credLoginPassword', 'webPassword', 'loginPassword', 'password', 'pass'];
    else if (prop === 'credTPassOrPin') aliases = ['credTPassOrPin', 'webTPin', 'tPassOrPin', 'tPin', 'tPass', 'pin'];
    else if (prop === 'credCardPin') aliases = ['credCardPin', 'cardPin', 'atmPin'];
    else if (prop === 'acStatus') aliases = ['acStatus', 'credStatus', 'status', 'accountStatus'];
    else if (prop === 'credLoginPasswordEnc') aliases = ['credLoginPasswordEnc', 'webPasswordEnc', 'loginPasswordRaw', 'passwordRaw'];
    else if (prop === 'credTPassOrPinEnc') aliases = ['credTPassOrPinEnc', 'webTPinEnc', 'tPassOrPinRaw', 'pinRaw'];
    else if (prop === 'credAppLoginPin') aliases = ['credAppLoginPin', 'appPin', 'appLoginPin'];
    else if (prop === 'credAppTPin') aliases = ['credAppTPin', 'appTPin'];
    else if (prop === 'credAppLoginPinEnc') aliases = ['credAppLoginPinEnc', 'appPinEnc'];
    else if (prop === 'credAppTPinEnc') aliases = ['credAppTPinEnc', 'appTPinEnc'];
    else if (prop === 'credCardPinEnc') aliases = ['credCardPinEnc', 'cardPinEnc'];
    else if (prop === 'idType') aliases = ['idType', 'documentType', 'type'];
    else if (prop === 'idNumber') aliases = ['idNumber', 'number', 'idNo'];
    else if (prop === 'idName') aliases = ['idName', 'name', 'holder'];
    else if (prop === 'validFrom') aliases = ['validFrom', 'issued', 'from'];
    else if (prop === 'validTo') aliases = ['validTo', 'expiry', 'expires', 'to'];
    else if (prop === 'cardLabel') aliases = ['cardLabel', 'label', 'title'];
    else if (prop === 'cardNumber') aliases = ['cardNumber', 'number', 'cardNo'];
    else if (prop === 'cardExpiry') aliases = ['cardExpiry', 'expiry', 'expires', 'exp'];
    else if (prop === 'cardCvv') aliases = ['cardCvv', 'cvv', 'cvv2'];
    else if (prop === 'cardHolder') aliases = ['cardHolder', 'holder', 'name'];

    const colIdx = findCol(aliases);
    if (colIdx !== -1) {
      map[prop] = colIdx;
    }
  });

  return map;
}

function valueAt_(row, idx) {
  if (idx === undefined || idx < 0) return '';
  return row[idx] === undefined || row[idx] === null ? '' : row[idx];
}

function setAt_(row, idx, val) {
  if (idx === undefined || idx < 0) return;
  row[idx] = val;
}

function json(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
