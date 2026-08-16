require 'boundry'

RSpec.describe Boundry::Client do
  it 'sends through the ergonomic emails resource' do
    api = instance_double(Boundry::DefaultApi)
    allow(api).to receive(:send_email).and_return(Boundry::Id.new(id: 'email_123'))
    client = described_class.new(api_key: 'bnd_test_secret', api: api)

    email = client.emails.send(
      from: 'hello@example.com',
      to: 'person@example.net',
      subject: 'Hello',
      text: 'Hello'
    )

    expect(email.id).to eq('email_123')
    expect(api).to have_received(:send_email) do |request, _options|
      expect(request.from).to eq('hello@example.com')
      expect(request.subject).to eq('Hello')
    end
  end
end
