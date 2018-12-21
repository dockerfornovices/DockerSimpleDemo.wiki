#!/usr/bin/env python3

# See https://developers.google.com/drive/api/v3/quickstart/python
# for instructions

from googleapiclient.discovery import build
from httplib2 import Http
from oauth2client import file, client, tools

# If modifying these scopes, delete the file token.json.
SCOPES = 'https://www.googleapis.com/auth/drive'


"""Shows basic usage of the Drive v3 API.
Prints the names and ids of the first 10 files the user has access to.
"""
# The file token.json stores the user's access and refresh tokens, and is
# created automatically when the authorization flow completes for the first
# time.
store = file.Storage('token.json')
creds = store.get()
if not creds or creds.invalid:
    flow = client.flow_from_clientsecrets('credentials.json', SCOPES)
    creds = tools.run_flow(flow, store)

drive_service = build('drive', 'v3', http=creds.authorize(Http()))

# Call the Drive v3 API
file_metadata = {
    'name': 'WorkBook',
    'mimeType': 'application/vnd.google-apps.doc'
}


media = MediaFileUpload('WorkBook.docx',
                        mimetype='application/ms-word')
                        
file = drive_service.files().create(body=file_metadata,
                                    media_body=media,
                                    fields='id').execute()
print ('File ID: %s' % file.get('id'))
