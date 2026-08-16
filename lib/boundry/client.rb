# frozen_string_literal: true

require 'uri'

module Boundry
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
    attr_reader :api, :emails

    def initialize(api_key: ENV['BOUNDRY_API_KEY'], base_url: nil, api: nil)
      raise ArgumentError, 'Missing Boundry API key. Pass api_key or set BOUNDRY_API_KEY.' if api_key.to_s.empty?

      @api = api || build_api(api_key, base_url)
      @emails = Emails.new(@api)
    end

    private

    def build_api(api_key, base_url)
      configuration = Configuration.new
      configuration.access_token = api_key
      if base_url
        uri = URI(base_url)
        configuration.scheme = uri.scheme
        configuration.host = uri.host
        configuration.base_path = uri.path
        configuration.ignore_operation_servers = true
      end
      DefaultApi.new(ApiClient.new(configuration))
    end
  end
end
