var SHEET_CONFIG = {
  debts: [
    'id',
    'name',
    'type',
    'dueDay',
    'dueRule',
    'defaultAmount',
    'note',
    'color',
    'active',
    'createdAt'
  ],
  payments: [
    'id',
    'debtId',
    'month',
    'amount',
    'paidAmount',
    'status',
    'paidDate',
    'paymentMethod',
    'note',
    'updatedAt'
  ],
  incomes: ['id', 'month', 'amount', 'note', 'createdAt']
};

function doGet(event) {
  try {
    var params = event.parameter || {};
    if (params.action === 'ping') {
      ensureSheets();
      return jsonResponse({ ok: true });
    }

    if (params.action === 'list') {
      var rows = readRows(params.sheet);
      var filteredRows = params.month
        ? rows.filter(function(row) {
            return String(row.month) === String(params.month);
          })
        : rows;
      return jsonResponse({ ok: true, rows: filteredRows });
    }

    return jsonResponse({ ok: false, error: 'Unknown action' });
  } catch (error) {
    return jsonResponse({ ok: false, error: String(error.message || error) });
  }
}

function doPost(event) {
  try {
    ensureSheets();
    var body = JSON.parse(event.postData.contents || '{}');

    if (body.action === 'replace') {
      replaceRows(body.sheet, body.rows || []);
      return jsonResponse({ ok: true });
    }

    if (body.action === 'upsert') {
      upsertRow(body.sheet, body.row || {}, body.key || 'id');
      return jsonResponse({ ok: true });
    }

    return jsonResponse({ ok: false, error: 'Unknown action' });
  } catch (error) {
    return jsonResponse({ ok: false, error: String(error.message || error) });
  }
}

function ensureSheets() {
  Object.keys(SHEET_CONFIG).forEach(function(sheetName) {
    var sheet = getOrCreateSheet(sheetName);
    var headers = SHEET_CONFIG[sheetName];
    var existingHeaders = sheet
      .getRange(1, 1, 1, headers.length)
      .getValues()[0];
    var mustReset = headers.some(function(header, index) {
      return existingHeaders[index] !== header;
    });

    if (mustReset) {
      sheet.clear();
      sheet.getRange(1, 1, 1, headers.length).setValues([headers]);
    }
  });
}

function replaceRows(sheetName, rows) {
  var sheet = getConfiguredSheet(sheetName);
  var headers = SHEET_CONFIG[sheetName];
  sheet.clearContents();
  sheet.getRange(1, 1, 1, headers.length).setValues([headers]);

  if (rows.length === 0) {
    return;
  }

  var values = rows.map(function(row) {
    return headers.map(function(header) {
      return encodeCell(row[header]);
    });
  });
  sheet.getRange(2, 1, values.length, headers.length).setValues(values);
}

function upsertRow(sheetName, row, key) {
  var rows = readRows(sheetName);
  var index = rows.findIndex(function(item) {
    return String(item[key]) === String(row[key]);
  });

  if (index >= 0) {
    rows[index] = row;
  } else {
    rows.push(row);
  }

  replaceRows(sheetName, rows);
}

function readRows(sheetName) {
  var sheet = getConfiguredSheet(sheetName);
  var headers = SHEET_CONFIG[sheetName];
  var lastRow = sheet.getLastRow();

  if (lastRow < 2) {
    return [];
  }

  var values = sheet.getRange(2, 1, lastRow - 1, headers.length).getValues();
  return values
    .filter(function(row) {
      return row.some(function(cell) {
        return cell !== '';
      });
    })
    .map(function(row) {
      var item = {};
      headers.forEach(function(header, index) {
        item[header] = decodeCell(row[index]);
      });
      return item;
    });
}

function getConfiguredSheet(sheetName) {
  if (!SHEET_CONFIG[sheetName]) {
    throw new Error('Unknown sheet: ' + sheetName);
  }
  return getOrCreateSheet(sheetName);
}

function getOrCreateSheet(sheetName) {
  var spreadsheet = SpreadsheetApp.getActiveSpreadsheet();
  return spreadsheet.getSheetByName(sheetName) || spreadsheet.insertSheet(sheetName);
}

function encodeCell(value) {
  if (value === null || value === undefined) {
    return '';
  }
  return value;
}

function decodeCell(value) {
  if (value === '') {
    return null;
  }
  return value;
}

function jsonResponse(payload) {
  return ContentService
    .createTextOutput(JSON.stringify(payload))
    .setMimeType(ContentService.MimeType.JSON);
}
