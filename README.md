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
