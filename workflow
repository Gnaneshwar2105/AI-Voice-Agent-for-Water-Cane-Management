{
  "nodes": [
    {
      "parameters": {
        "content": "## FLOW A: Voice order -> Google Sheet\nQR code -> Vapi voice agent collects details -> calls this webhook (tool call) -> saved to sheet.\nEdit PRICE in 'Parse Order' node.",
        "height": 140,
        "width": 620
      },
      "name": "Note A",
      "type": "n8n-nodes-base.stickyNote",
      "typeVersion": 1,
      "position": [
        -496,
        -416
      ],
      "id": "e9573148-1a78-42c0-bce2-69a0c16890b1"
    },
    {
      "parameters": {
        "httpMethod": "POST",
        "path": "bottle-order",
        "responseMode": "responseNode",
        "options": {}
      },
      "name": "Voice Agent Webhook",
      "type": "n8n-nodes-base.webhook",
      "typeVersion": 2,
      "position": [
        -400,
        -192
      ],
      "webhookId": "bottle-order",
      "id": "100b8271-a823-4896-9eee-efb82f019fd6"
    },
    {
      "parameters": {
        "jsCode": "const body = $input.first().json.body || {};\nconst msg = body.message || body;\nconst call = (msg.toolCallList || msg.toolCalls || [])[0] || {};\nlet args = (call.function && call.function.arguments) || call.arguments || {};\nif (typeof args === 'string') args = JSON.parse(args);\n\n// ====== EDIT PRICES (per 15L bottle) ======\nconst PRICE = { normal: 30, cool: 50 };\n// ==========================================\n\nconst type = String(args.water_type || 'normal').toLowerCase().includes('cool') ? 'Cool' : 'Normal';\nconst qty = Number(args.bottles) || 0;\nconst total = qty * PRICE[type.toLowerCase()];\n\nreturn [{ json: {\n  toolCallId: call.id || '',\n  'Order Time': new Date().toISOString(),\n  'Name': args.name || '',\n  'Phone 1': args.phone1 || '',\n  'Phone 2': args.phone2 || '',\n  'Bottles': qty,\n  'Water Type': type,\n  'Total Cost': total\n}}];"
      },
      "name": "Parse Order",
      "type": "n8n-nodes-base.code",
      "typeVersion": 2,
      "position": [
        -176,
        -192
      ],
      "id": "ee223e0f-a8ca-4cff-806f-bd4aa2b6ec18"
    },
    {
      "parameters": {
        "operation": "append",
        "documentId": {
          "__rl": true,
          "value": "1yN_XhBGT_sHIL5PvT-zxHCUgcA6jHM3Js81p_iQ-aF0",
          "mode": "id"
        },
        "sheetName": {
          "__rl": true,
          "value": "https://docs.google.com/spreadsheets/d/1yN_XhBGT_sHIL5PvT-zxHCUgcA6jHM3Js81p_iQ-aF0/edit?gid=0#gid=0",
          "mode": "url"
        },
        "columns": {
          "mappingMode": "defineBelow",
          "value": {},
          "matchingColumns": [],
          "schema": [
            {
              "id": "Order Time",
              "displayName": "Order Time",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Name",
              "displayName": "Name",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Phone 1",
              "displayName": "Phone 1",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Phone 2",
              "displayName": "Phone 2",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Bottles",
              "displayName": "Bottles",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Water Type",
              "displayName": "Water Type",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Total Cost",
              "displayName": "Total Cost",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Returned",
              "displayName": "Returned",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            },
            {
              "id": "Call Status",
              "displayName": "Call Status",
              "required": false,
              "defaultMatch": false,
              "display": true,
              "type": "string",
              "canBeUsedToMatch": true
            }
          ],
          "attemptToConvertTypes": false,
          "convertFieldsToString": false
        },
        "options": {}
      },
      "name": "Save to Sheet",
      "type": "n8n-nodes-base.googleSheets",
      "typeVersion": 4.5,
      "position": [
        48,
        -192
      ],
      "id": "ea4a676d-0d0b-45ef-a287-4bce5f2ba1a3",
      "credentials": {
        "googleSheetsOAuth2Api": {
          "id": "LFB7G3pbEb2j3QNe",
          "name": "Google Sheets account"
        }
      }
    },
    {
      "parameters": {
        "respondWith": "json",
        "responseBody": "={{ JSON.stringify({ results: [{ toolCallId: $('Parse Order').item.json.toolCallId, result: 'Order saved. Total cost is ' + $('Parse Order').item.json['Total Cost'] + ' rupees. Thank you!' }] }) }}",
        "options": {}
      },
      "name": "Reply to Voice Agent",
      "type": "n8n-nodes-base.respondToWebhook",
      "typeVersion": 1.1,
      "position": [
        272,
        -192
      ],
      "id": "c0c230b4-6242-4b6a-ad32-b0757e56434b"
    },
    {
      "parameters": {
        "content": "## FLOW B: 24h return check\nEvery hour: read sheet -> keep rows where Returned checkbox is NOT ticked, order older than 24h, and not called yet -> AI agent calls customer -> mark 'Call Status'.",
        "height": 140,
        "width": 760
      },
      "name": "Note B",
      "type": "n8n-nodes-base.stickyNote",
      "typeVersion": 1,
      "position": [
        -496,
        32
      ],
      "id": "4d66b9a6-8d68-41b6-bd34-6f37897b066c"
    },
    {
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "hours"
            }
          ]
        }
      },
      "name": "Every Hour",
      "type": "n8n-nodes-base.scheduleTrigger",
      "typeVersion": 1.2,
      "position": [
        -400,
        256
      ],
      "id": "80566dd7-d52e-4698-8ff6-572228f1e3e9"
    },
    {
      "parameters": {
        "documentId": {
          "__rl": true,
          "value": "YOUR_GOOGLE_SHEET_ID",
          "mode": "id"
        },
        "sheetName": {
          "__rl": true,
          "value": "Orders",
          "mode": "name"
        },
        "options": {}
      },
      "name": "Read Orders",
      "type": "n8n-nodes-base.googleSheets",
      "typeVersion": 4.5,
      "position": [
        -176,
        256
      ],
      "id": "179352ba-2592-49f3-88a7-8a7b055f8bbd",
      "credentials": {
        "googleSheetsOAuth2Api": {
          "id": "LFB7G3pbEb2j3QNe",
          "name": "Google Sheets account"
        }
      }
    },
    {
      "parameters": {
        "jsCode": "const now = Date.now();\nconst DAY = 24 * 60 * 60 * 1000;\n\nreturn $input.all().filter(i => {\n  const r = i.json;\n  const returned = String(r['Returned'] || '').trim().toUpperCase() === 'TRUE';\n  const alreadyCalled = String(r['Call Status'] || '').trim() !== '';\n  const t = new Date(r['Order Time']).getTime();\n  return !returned && !alreadyCalled && t && (now - t) >= DAY;\n});"
      },
      "name": "Due for Call",
      "type": "n8n-nodes-base.code",
      "typeVersion": 2,
      "position": [
        48,
        256
      ],
      "id": "d4a7b3bf-ef16-47b3-8b9c-37dbcf647b27"
    },
    {
      "parameters": {
        "method": "POST",
        "url": "https://api.vapi.ai/call",
        "authentication": "genericCredentialType",
        "genericAuthType": "httpHeaderAuth",
        "sendBody": true,
        "specifyBody": "json",
        "jsonBody": "={{ JSON.stringify({ assistantId: 'YOUR_RETURN_REMINDER_ASSISTANT_ID', phoneNumberId: 'YOUR_VAPI_PHONE_NUMBER_ID', customer: { number: $json['Phone 1'], name: $json['Name'] }, assistantOverrides: { variableValues: { name: $json['Name'], bottles: String($json['Bottles']), orderTime: $json['Order Time'] } } }) }}",
        "options": {}
      },
      "name": "AI Agent Calls Customer",
      "type": "n8n-nodes-base.httpRequest",
      "typeVersion": 4.2,
      "position": [
        272,
        256
      ],
      "id": "b2931bb5-e319-44dd-9449-b40557fda4c5"
    },
    {
      "parameters": {
        "operation": "update",
        "documentId": {
          "__rl": true,
          "value": "YOUR_GOOGLE_SHEET_ID",
          "mode": "id"
        },
        "sheetName": {
          "__rl": true,
          "value": "Orders",
          "mode": "name"
        },
        "columns": {
          "mappingMode": "defineBelow",
          "value": {
            "row_number": "={{ $('Due for Call').item.json.row_number }}",
            "Call Status": "={{ 'Called ' + $now.toISO() }}"
          },
          "matchingColumns": [
            "row_number"
          ],
          "schema": []
        },
        "options": {}
      },
      "name": "Mark as Called",
      "type": "n8n-nodes-base.googleSheets",
      "typeVersion": 4.5,
      "position": [
        496,
        256
      ],
      "id": "c353e9ef-68b5-467b-ba0d-9e2751f0b3c7",
      "credentials": {
        "googleSheetsOAuth2Api": {
          "id": "LFB7G3pbEb2j3QNe",
          "name": "Google Sheets account"
        }
      }
    }
  ],
  "connections": {
    "Voice Agent Webhook": {
      "main": [
        [
          {
            "node": "Parse Order",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Parse Order": {
      "main": [
        [
          {
            "node": "Save to Sheet",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Save to Sheet": {
      "main": [
        [
          {
            "node": "Reply to Voice Agent",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Every Hour": {
      "main": [
        [
          {
            "node": "Read Orders",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Read Orders": {
      "main": [
        [
          {
            "node": "Due for Call",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Due for Call": {
      "main": [
        [
          {
            "node": "AI Agent Calls Customer",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "AI Agent Calls Customer": {
      "main": [
        [
          {
            "node": "Mark as Called",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  },
  "pinData": {},
  "meta": {
    "templateCredsSetupCompleted": true,
    "instanceId": "ba8c348856b3e2ada34a54bf7c0e0bc3fd9f0a37686f7ecb51424cc60274d020"
  }
}
