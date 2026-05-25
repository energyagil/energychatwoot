class Whatsapp::TemplateManagementService
  WHATSAPP_API_VERSION = 'v14.0'.freeze
  TEMPLATE_STATUS_PENDING = 'PENDING'.freeze

  def initialize(whatsapp_channel)
    @whatsapp_channel = whatsapp_channel
  end

  # List templates from local JSONB (already synced)
  def list_templates(filters = {})
    templates = @whatsapp_channel.message_templates || []
    templates = filter_by_status(templates, filters[:status])
    templates = filter_by_category(templates, filters[:category])
    templates = filter_by_search(templates, filters[:search])
    templates
  end

  # Create template via Meta API
  def create_template(params)
    request_body = build_request_body(params)
    response = HTTParty.post(
      "#{business_account_path}/message_templates",
      headers: api_headers,
      body: request_body.to_json
    )
    result = process_creation_response(response, params)
    sync_templates_after_change if result[:success]
    result
  end

  # Delete template via Meta API
  def delete_template(template_name)
    response = HTTParty.delete(
      "#{business_account_path}/message_templates?name=#{template_name}",
      headers: api_headers
    )
    result = { success: response.success?, response_body: response.body }
    sync_templates_after_change if result[:success]
    result
  end

  # Get live status from Meta API
  def get_template_status(template_name)
    response = HTTParty.get(
      "#{business_account_path}/message_templates?name=#{template_name}",
      headers: api_headers
    )

    if response.success? && response['data']&.any?
      template_data = response['data'].first
      {
        success: true,
        template: {
          id: template_data['id'],
          name: template_data['name'],
          status: template_data['status'],
          category: template_data['category'],
          language: template_data['language'],
          components: template_data['components'],
          rejected_reason: template_data['rejected_reason']
        }
      }
    else
      { success: false, error: 'Template not found' }
    end
  rescue StandardError => e
    Rails.logger.error "Error fetching template status: #{e.message}"
    { success: false, error: e.message }
  end

  private

  def filter_by_status(templates, status)
    return templates unless status.present?

    templates.select { |t| t['status']&.upcase == status.upcase }
  end

  def filter_by_category(templates, category)
    return templates unless category.present?

    templates.select { |t| t['category']&.upcase == category.upcase }
  end

  def filter_by_search(templates, search)
    return templates unless search.present?

    search_term = search.downcase
    templates.select { |t| t['name']&.downcase&.include?(search_term) }
  end

  def build_request_body(params)
    {
      name: params[:name],
      language: params[:language] || 'en',
      category: params[:category] || 'UTILITY',
      components: build_components(params)
    }
  end

  def build_components(params)
    components = []
    components << build_header_component(params) if params[:header_format].present? && params[:header_format] != 'NONE'
    components << build_body_component(params)
    components << build_footer_component(params) if params[:footer_text].present?
    components << build_buttons_component(params[:buttons]) if params[:buttons].present? && params[:buttons].any?
    components
  end

  def build_header_component(params)
    header = { type: 'HEADER', format: params[:header_format] }

    case params[:header_format]
    when 'TEXT'
      header[:text] = params[:header_text]
      if params[:header_text]&.include?('{{')
        header[:example] = { header_text: [params[:header_example] || 'Example'] }
      end
    when 'IMAGE', 'VIDEO', 'DOCUMENT'
      header[:example] = { header_handle: [params[:header_example_url]] } if params[:header_example_url].present?
    end

    header
  end

  def build_body_component(params)
    body = { type: 'BODY', text: params[:body_text] }

    # Extract variables and add examples if present
    variables = params[:body_text]&.scan(/\{\{(\d+)\}\}/)&.flatten || []
    if variables.any? && params[:body_examples].present?
      body[:example] = { body_text: [params[:body_examples]] }
    end

    body
  end

  def build_footer_component(params)
    { type: 'FOOTER', text: params[:footer_text] }
  end

  def build_buttons_component(buttons)
    built_buttons = buttons.map do |button|
      btn = { type: button[:type], text: button[:text] }
      btn[:url] = button[:url] if button[:type] == 'URL'
      btn[:phone_number] = button[:phone_number] if button[:type] == 'PHONE_NUMBER'
      if button[:type] == 'URL' && button[:url]&.include?('{{')
        btn[:example] = [button[:example] || 'https://example.com']
      end
      btn
    end

    { type: 'BUTTONS', buttons: built_buttons }
  end

  def process_creation_response(response, params)
    if response.success?
      {
        success: true,
        template_id: response['id'],
        template_name: params[:name],
        language: params[:language] || 'en',
        category: params[:category] || 'UTILITY',
        status: TEMPLATE_STATUS_PENDING
      }
    else
      Rails.logger.error "WhatsApp template creation failed: #{response.code} - #{response.body}"
      {
        success: false,
        error: 'Template creation failed',
        response_body: response.body
      }
    end
  end

  def sync_templates_after_change
    @whatsapp_channel.sync_templates
  rescue StandardError => e
    Rails.logger.error "Failed to sync templates after change: #{e.message}"
  end

  def business_account_path
    "#{api_base_path}/#{WHATSAPP_API_VERSION}/#{@whatsapp_channel.provider_config['business_account_id']}"
  end

  def api_headers
    {
      'Authorization' => "Bearer #{@whatsapp_channel.provider_config['api_key']}",
      'Content-Type' => 'application/json'
    }
  end

  def api_base_path
    ENV.fetch('WHATSAPP_CLOUD_BASE_URL', 'https://graph.facebook.com')
  end
end
