# Boundry Ruby SDK

```bash
gem install boundry
```

```ruby
require 'boundry'

client = Boundry::Client.new(api_key: ENV['BOUNDRY_API_KEY'])
email = client.emails.send(
  from: 'hello@example.com',
  to: 'person@example.net',
  subject: 'Hello from Boundry',
  html: '<strong>Hello</strong>'
)

puts email.id
```

The complete generated API is also available as `client.api`.

## Inboxes, threads, drafts and labels

An inbox is a receiving address on one of your domains. Pass its id (`ibx_...`)
or the address wherever a method takes `inbox`. The method names and shapes
follow Resend's Inboxes API, so a move from Resend changes the base URL and the
key. Assignment and the inbox agent are not supported, and `forwarding` is
stored but does not deliver mail yet.

```ruby
inbox = client.inboxes.create(email_address: 'help@example.com', name: 'Help', from_name: 'Ada at Example').id
client.inboxes.list
client.inboxes.get(inbox)
client.inboxes.update(inbox, name: 'Customer help')

threads = client.inboxes.threads.list(inbox, read: false)
emails = client.inboxes.threads.emails(inbox, threads.data.first.id)

client.inboxes.threads.search(inbox, query: 'invoice', has_attachment: true)
client.inboxes.threads.reply(inbox, threads.data.first.id, emails.data.last.id, { text: 'Thanks, on it.' }, idempotency_key: 'reply-1')
client.inboxes.threads.forward(inbox, threads.data.first.id, emails.data.first.id, to: ['legal@example.org'])
client.inboxes.threads.update(inbox, threads.data.first.id, read: true, folder: 'archive')
client.inboxes.threads.remove(inbox, threads.data.first.id) # trash; purged after 30 days

label = client.inboxes.labels.create(inbox, name: 'Urgent', color: '#ff0000').id
client.inboxes.threads.labels.add(inbox, threads.data.first.id, [label])
client.inboxes.threads.list(inbox, labels: label)

draft = client.inboxes.drafts.create(inbox, to: ['buyer@example.net'], subject: 'Your order', text: 'It shipped.')
client.inboxes.drafts.send_draft(inbox, draft.id)
client.inboxes.remove(inbox)
```
