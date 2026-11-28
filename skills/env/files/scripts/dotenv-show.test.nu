use std/assert
use dotenv-show.nu

def test-masks-secret-values []: nothing -> nothing {
    let dotenv = "APP_PORT=60000
SESSION_SECRET=s3cr3t
CALDAV_URL=https://mail.example.test/dav?a=b
ADMIN_EMAIL=demo@example.test
"

    assert equal ($dotenv | dotenv-show mask-secrets) [
        {key: APP_PORT, value: '60000'}
        {key: SESSION_SECRET, value: '***'}
        {key: CALDAV_URL, value: 'https://mail.example.test/dav?a=b'}
        {key: ADMIN_EMAIL, value: '***'}
    ]
}
