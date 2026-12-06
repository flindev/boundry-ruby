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

  it 'wraps the generated inbox operations in inboxes.threads' do
    api = instance_double(Boundry::DefaultApi)
    inboxes_api = instance_double(Boundry::InboxesApi)
    %i[list_inbox_threads search_inbox_threads get_inbox_thread delete_inbox_thread
       reply_to_inbox_thread_email forward_inbox_thread_email].each do |operation|
      allow(inboxes_api).to receive(operation)
    end
    client = described_class.new(api_key: 'bnd_test_secret', api: api, inboxes_api: inboxes_api)
    inbox = 'help@example.com'

    client.inboxes.threads.list(inbox, folders: 'inbox,archive', read: false)
    client.inboxes.threads.search(inbox, query: 'invoice', has_attachment: true)
    client.inboxes.threads.get(inbox, 'thr_123')
    client.inboxes.threads.delete(inbox, 'thr_123')
    client.inboxes.threads.reply(inbox, 'thr_123', 'inb_456', { text: 'Thanks' }, idempotency_key: 'reply-1')
    client.inboxes.threads.forward(inbox, 'thr_123', 'inb_456', to: ['legal@example.org'])

    expect(inboxes_api).to have_received(:list_inbox_threads).with(inbox, folders: 'inbox,archive', read: false)
    expect(inboxes_api).to have_received(:search_inbox_threads).with(inbox, query: 'invoice', has_attachment: true)
    expect(inboxes_api).to have_received(:get_inbox_thread).with(inbox, 'thr_123')
    expect(inboxes_api).to have_received(:delete_inbox_thread).with(inbox, 'thr_123')
    expect(inboxes_api).to have_received(:reply_to_inbox_thread_email) do |inbox_id, thread_id, email_id, request, options|
      expect([inbox_id, thread_id, email_id]).to eq([inbox, 'thr_123', 'inb_456'])
      expect(request.text).to eq('Thanks')
      expect(options).to eq(idempotency_key: 'reply-1')
    end
    expect(inboxes_api).to have_received(:forward_inbox_thread_email) do |_inbox, _thread_id, _email_id, request, _options|
      expect(request.to).to eq(['legal@example.org'])
    end
  end

  it 'wraps inbox create, list, get, update, remove, drafts and labels' do
    api = instance_double(Boundry::DefaultApi)
    inboxes_api = instance_double(Boundry::InboxesApi)
    %i[create_inbox list_inboxes get_inbox update_inbox delete_inbox create_inbox_label delete_inbox_label
       add_inbox_thread_labels set_inbox_thread_labels remove_inbox_thread_label create_inbox_draft
       send_inbox_draft delete_inbox_draft delete_inbox_thread].each do |operation|
      allow(inboxes_api).to receive(operation)
    end
    client = described_class.new(api_key: 'bnd_test_secret', api: api, inboxes_api: inboxes_api)
    inbox = 'ibx_123'

    client.inboxes.create(email_address: 'support@example.com', from_name: 'Ada')
    client.inboxes.list(limit: 5)
    client.inboxes.get(inbox)
    client.inboxes.update(inbox, name: 'Help')
    client.inboxes.remove(inbox)
    client.inboxes.labels.create(inbox, name: 'Urgent', color: '#ff0000')
    client.inboxes.labels.remove(inbox, 'lbl_1')
    client.inboxes.threads.labels.add(inbox, 'thr_1', ['lbl_1'])
    client.inboxes.threads.labels.set(inbox, 'thr_1', ['lbl_2'])
    client.inboxes.threads.labels.remove(inbox, 'thr_1', 'lbl_2')
    client.inboxes.drafts.create(inbox, { to: ['a@example.net'], subject: 'Hi', text: 'Body' }, idempotency_key: 'draft-1')
    client.inboxes.drafts.send_draft(inbox, 'drf_1', idempotency_key: 'send-1')
    client.inboxes.drafts.remove(inbox, 'drf_1')
    client.inboxes.threads.remove(inbox, 'thr_1')

    expect(inboxes_api).to have_received(:create_inbox) do |request|
      expect(request.email_address).to eq('support@example.com')
      expect(request.from_name).to eq('Ada')
    end
    expect(inboxes_api).to have_received(:list_inboxes) { |options| expect(options).to eq(limit: 5) }
    expect(inboxes_api).to have_received(:get_inbox).with(inbox)
    expect(inboxes_api).to have_received(:delete_inbox).with(inbox)
    expect(inboxes_api).to have_received(:delete_inbox_label).with(inbox, 'lbl_1')
    expect(inboxes_api).to have_received(:add_inbox_thread_labels) do |_inbox, _thread, request|
      expect(request.labels).to eq(['lbl_1'])
    end
    expect(inboxes_api).to have_received(:remove_inbox_thread_label).with(inbox, 'thr_1', 'lbl_2')
    expect(inboxes_api).to have_received(:create_inbox_draft) do |_inbox, request, options|
      expect(request.subject).to eq('Hi')
      expect(options).to eq(idempotency_key: 'draft-1')
    end
    expect(inboxes_api).to have_received(:send_inbox_draft) do |_inbox, _draft, options|
      expect(options[:idempotency_key]).to eq('send-1')
      expect(options[:send_inbox_draft_request]).to be_a(Boundry::SendInboxDraftRequest)
    end
    expect(inboxes_api).to have_received(:delete_inbox_draft).with(inbox, 'drf_1')
    expect(inboxes_api).to have_received(:delete_inbox_thread).with(inbox, 'thr_1')
  end
end
