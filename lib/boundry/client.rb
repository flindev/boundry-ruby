# frozen_string_literal: true

require 'uri'

module Boundry
  # Shared by the inbox resources: attributes arrive as a hash or keywords.
  module InboxHelpers
    private

    def attributes_from(params, keywords)
      unless params.nil? || keywords.empty?
        raise ArgumentError, 'Pass attributes as a hash or keyword arguments, not both.'
      end

      (params || keywords).transform_keys(&:to_sym)
    end

    def idempotency_options(idempotency_key)
      idempotency_key ? { idempotency_key: idempotency_key } : {}
    end
  end

  # Labels of one inbox. Create them here, then put them on threads with threads.labels.
  class InboxLabels
    include InboxHelpers

    def initialize(api)
      @api = api
    end

    def list(inbox)
      @api.list_inbox_labels(inbox)
    end

    def create(inbox, params = nil, **keywords)
      @api.create_inbox_label(inbox, CreateInboxLabelRequest.new(attributes_from(params, keywords)))
    end

    def update(inbox, label_id, params = nil, **keywords)
      @api.update_inbox_label(inbox, label_id, UpdateInboxLabelRequest.new(attributes_from(params, keywords)))
    end

    # Delete a label. Threads that carried it lose it.
    def remove(inbox, label_id)
      @api.delete_inbox_label(inbox, label_id)
    end
  end

  # Labels on one thread. Pass label ids from inboxes.labels.
  class InboxThreadLabels
    def initialize(api)
      @api = api
    end

    # Add labels and keep the ones already there.
    def add(inbox, thread_id, labels)
      @api.add_inbox_thread_labels(inbox, thread_id, AddInboxThreadLabelsRequest.new(labels: labels))
    end

    # Replace every label on the thread with this list.
    def set(inbox, thread_id, labels)
      @api.set_inbox_thread_labels(inbox, thread_id, SetInboxThreadLabelsRequest.new(labels: labels))
    end

    def remove(inbox, thread_id, label_id)
      @api.remove_inbox_thread_label(inbox, thread_id, label_id)
    end
  end

  # Drafts of one inbox. A thread can hold one reply draft at a time.
  class InboxDrafts
    include InboxHelpers

    def initialize(api)
      @api = api
    end

    # Options: limit, after, before.
    def list(inbox, **options)
      @api.list_inbox_drafts(inbox, options)
    end

    # Pass thread_id and reply_to_email_id to draft a reply.
    def create(inbox, params = nil, idempotency_key: nil, **keywords)
      request = CreateInboxDraftRequest.new(attributes_from(params, keywords))
      @api.create_inbox_draft(inbox, request, idempotency_options(idempotency_key))
    end

    def get(inbox, draft_id)
      @api.get_inbox_draft(inbox, draft_id)
    end

    def update(inbox, draft_id, params = nil, **keywords)
      @api.update_inbox_draft(inbox, draft_id, UpdateInboxDraftRequest.new(attributes_from(params, keywords)))
    end

    def remove(inbox, draft_id)
      @api.delete_inbox_draft(inbox, draft_id)
    end

    # Send a draft. A reply draft goes out in its thread. Named send_draft because Ruby already has send.
    def send_draft(inbox, draft_id, params = nil, idempotency_key: nil, **keywords)
      # The body is optional in the spec, so the generator takes it in the options hash.
      options = idempotency_options(idempotency_key)
      options[:send_inbox_draft_request] = SendInboxDraftRequest.new(attributes_from(params, keywords))
      @api.send_inbox_draft(inbox, draft_id, options)
    end
  end

  # Email conversations of one inbox, a receiving address on one of your domains.
  # The shapes match Resend's Inboxes API. Assignment is not supported.
  class InboxThreads
    include InboxHelpers

    attr_reader :labels

    def initialize(api)
      @api = api
      @labels = InboxThreadLabels.new(api)
    end

    # List the inbox's threads, newest activity first.
    # Options: folders, labels, read, limit, after, before.
    def list(inbox, **options)
      @api.list_inbox_threads(inbox, options)
    end

    # Search the inbox's threads. Options: query, from, to, cc, bcc, has_attachment,
    # start_date, end_date, folders, labels, read, limit, after, before.
    def search(inbox, **options)
      @api.search_inbox_threads(inbox, options)
    end

    def get(inbox, thread_id)
      @api.get_inbox_thread(inbox, thread_id)
    end

    # Mark a thread read or unread, or move it to inbox, archive, spam or trash.
    def update(inbox, thread_id, params = nil, **keywords)
      @api.update_inbox_thread(inbox, thread_id, UpdateInboxThreadRequest.new(attributes_from(params, keywords)))
    end

    # Move a thread to the trash. It is deleted for good after 30 days.
    def remove(inbox, thread_id)
      @api.delete_inbox_thread(inbox, thread_id)
    end
    alias delete remove

    # The emails in a thread, oldest first, with their direction. Options: limit, after, before.
    def emails(inbox, thread_id, **options)
      @api.list_inbox_thread_emails(inbox, thread_id, options)
    end

    def email(inbox, thread_id, email_id)
      @api.get_inbox_thread_email(inbox, thread_id, email_id)
    end

    # Reply to one email. Boundry sets In-Reply-To, References and the recipient.
    def reply(inbox, thread_id, email_id, params = nil, idempotency_key: nil, **keywords)
      request = ReplyToInboxThreadEmailRequest.new(attributes_from(params, keywords))
      @api.reply_to_inbox_thread_email(inbox, thread_id, email_id, request, idempotency_options(idempotency_key))
    end

    # Forward one email, quoted, to the recipients in `to`. Needs a full-access key.
    def forward(inbox, thread_id, email_id, params = nil, idempotency_key: nil, **keywords)
      request = ForwardInboxThreadEmailRequest.new(attributes_from(params, keywords))
      @api.forward_inbox_thread_email(inbox, thread_id, email_id, request, idempotency_options(idempotency_key))
    end
  end

  # Create, list, get, update and remove inboxes, plus their threads, drafts and
  # labels. Pass an inbox's id (ibx_...) or its address wherever a method takes inbox.
  class Inboxes
    include InboxHelpers

    attr_reader :threads, :drafts, :labels

    def initialize(api)
      @api = api
      @threads = InboxThreads.new(api)
      @drafts = InboxDrafts.new(api)
      @labels = InboxLabels.new(api)
    end

    def create(params = nil, **keywords)
      @api.create_inbox(CreateInboxRequest.new(attributes_from(params, keywords)))
    end

    # Options: limit, after, before.
    def list(**options)
      @api.list_inboxes(options)
    end

    def get(inbox)
      @api.get_inbox(inbox)
    end

    def update(inbox, params = nil, **keywords)
      @api.update_inbox(inbox, UpdateInboxRequest.new(attributes_from(params, keywords)))
    end

    # Delete an inbox with its labels and drafts. Mail sent to the address is no longer filed under it.
    def remove(inbox)
      @api.delete_inbox(inbox)
    end
  end

  # Sends and manages regional email.
  class Emails
    def initialize(api)
      @api = api
    end

    def send(params = nil, idempotency_key: nil, **keywords)
      unless params.nil? || keywords.empty?
        raise ArgumentError, 'Pass email attributes as a hash or keyword arguments, not both.'
      end

      attributes = (params || keywords).transform_keys(&:to_sym)
      attributes[:to] = SendEmailRequestTo.build(attributes[:to])
      request = SendEmailRequest.new(attributes)
      options = idempotency_key ? { idempotency_key: idempotency_key } : {}
      @api.send_email(request, options)
    end
  end

  # The official Boundry client.
  class Client
    attr_reader :api, :emails, :inboxes, :inboxes_api

    def initialize(api_key: ENV['BOUNDRY_API_KEY'], base_url: nil, api: nil, inboxes_api: nil)
      raise ArgumentError, 'Missing Boundry API key. Pass api_key or set BOUNDRY_API_KEY.' if api_key.to_s.empty?

      api_client = api ? nil : build_api_client(api_key, base_url)
      @api = api || DefaultApi.new(api_client)
      @inboxes_api = inboxes_api || InboxesApi.new(api_client || ApiClient.default)
      @emails = Emails.new(@api)
      @inboxes = Inboxes.new(@inboxes_api)
    end

    private

    def build_api_client(api_key, base_url)
      configuration = Configuration.new
      configuration.access_token = api_key
      if base_url
        uri = URI(base_url)
        configuration.scheme = uri.scheme
        configuration.host = uri.host
        configuration.base_path = uri.path
        configuration.ignore_operation_servers = true
      end
      ApiClient.new(configuration)
    end
  end
end
