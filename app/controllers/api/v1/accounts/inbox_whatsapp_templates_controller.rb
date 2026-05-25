class Api::V1::Accounts::InboxWhatsappTemplatesController < Api::V1::Accounts::BaseController
  before_action :fetch_inbox
  before_action :validate_whatsapp_cloud_channel

  def index
    service = Whatsapp::TemplateManagementService.new(@inbox.channel)
    templates = service.list_templates(filter_params)
    render json: { templates: templates }
  end

  def create
    template_params = extract_template_params
    return render_missing_body_error if template_params[:body_text].blank?

    service = Whatsapp::TemplateManagementService.new(@inbox.channel)
    result = service.create_template(template_params)
    render_creation_result(result)
  rescue ActionController::ParameterMissing
    render json: { error: 'Template parameters are required' }, status: :unprocessable_entity
  end

  def destroy
    template_name = params[:template_name]
    return render json: { error: 'Template name is required' }, status: :unprocessable_entity if template_name.blank?

    service = Whatsapp::TemplateManagementService.new(@inbox.channel)
    result = service.delete_template(template_name)

    if result[:success]
      render json: { message: 'Template deleted successfully' }
    else
      whatsapp_error = parse_whatsapp_error(result[:response_body])
      render json: { error: whatsapp_error[:user_message] || 'Failed to delete template' }, status: :unprocessable_entity
    end
  end

  def status
    template_name = params[:template_name]
    return render json: { error: 'Template name is required' }, status: :unprocessable_entity if template_name.blank?

    service = Whatsapp::TemplateManagementService.new(@inbox.channel)
    result = service.get_template_status(template_name)

    if result[:success]
      render json: { template: result[:template] }
    else
      render json: { error: result[:error] || 'Template not found' }, status: :not_found
    end
  end

  private

  def fetch_inbox
    @inbox = Current.account.inboxes.find(params[:inbox_id])
    authorize @inbox, :update?
  end

  def validate_whatsapp_cloud_channel
    return if @inbox.whatsapp? && @inbox.channel&.provider == 'whatsapp_cloud'

    render json: { error: 'Template management is only available for WhatsApp Cloud API channels' },
           status: :bad_request
  end

  def filter_params
    {
      status: params[:status],
      category: params[:category],
      search: params[:search]
    }.compact
  end

  def extract_template_params
    params.require(:template).permit(
      :name, :language, :category, :body_text, :footer_text,
      :header_format, :header_text, :header_example, :header_example_url,
      body_examples: [],
      buttons: [:type, :text, :url, :phone_number, :example]
    )
  end

  def render_missing_body_error
    render json: { error: 'Body text is required' }, status: :unprocessable_entity
  end

  def render_creation_result(result)
    if result[:success]
      render json: {
        template: {
          name: result[:template_name],
          template_id: result[:template_id],
          status: result[:status],
          language: result[:language],
          category: result[:category]
        }
      }, status: :created
    else
      whatsapp_error = parse_whatsapp_error(result[:response_body])
      error_message = whatsapp_error[:user_message] || result[:error]

      render json: {
        error: error_message,
        details: whatsapp_error[:technical_details]
      }, status: :unprocessable_entity
    end
  end

  def parse_whatsapp_error(response_body)
    return { user_message: nil, technical_details: nil } if response_body.blank?

    begin
      error_data = JSON.parse(response_body)
      whatsapp_error = error_data['error'] || {}

      user_message = whatsapp_error['error_user_msg'] || whatsapp_error['message']
      technical_details = {
        code: whatsapp_error['code'],
        subcode: whatsapp_error['error_subcode'],
        type: whatsapp_error['type'],
        title: whatsapp_error['error_user_title']
      }.compact

      { user_message: user_message, technical_details: technical_details }
    rescue JSON::ParserError
      { user_message: nil, technical_details: response_body }
    end
  end
end
