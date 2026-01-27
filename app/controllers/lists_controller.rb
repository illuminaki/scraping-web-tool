class ListsController < ApplicationController
  before_action :set_list, only: %i[ show edit update destroy generate_excel start_scraping import_txt send_email ]

  def index
    @lists = List.all
  end

  def show
  end

  def generate_excel
    service = ExcelExportService.new(list: @list)
    file_path = service.call
    send_file file_path,
              filename: "#{@list.name.parameterize}_#{Time.current.strftime("%Y%m%d_%H%M%S")}.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
              disposition: "attachment"
  rescue StandardError => e
    redirect_to @list, alert: "Error al generar Excel: #{e.message}"
  end

  def start_scraping
    count = 0
    @list.registers.where(title: [nil, ""]).find_each do |register|
      scraper = WebScraperService.new(register.url)
      result = scraper.call
      if scraper.success?
        register.update(result)
        count += 1
      end
    end
    redirect_to @list, notice: "Scraping completado. #{count} URLs procesadas."
  end

  def import_txt
    file = params[:file]
    if file.blank?
      redirect_to @list, alert: "Por favor selecciona un archivo TXT."
      return
    end
    service = UrlImportService.new(list: @list, file: file)
    service.call
    redirect_to @list, notice: service.message
  end

  def send_email
    subject = params[:subject] || params.dig(:email_campaign, :subject)
    body = params[:body] || params.dig(:email_campaign, :body)
    register_id = params[:register_id] || params.dig(:email_campaign, :register_id)

    if subject.blank? || body.blank?
      redirect_to @list, alert: "Asunto y cuerpo del correo son requeridos."
      return
    end

    count = 0
    
    if register_id.present?
      # Envío individual
      register = @list.registers.find_by(id: register_id)
      if register && register.emails.present?
        email = params.dig(:email_campaign, :email) || register.emails.split(",").first.strip
        service = EmailCampaignService.new(email: email, subject: subject, body: body, register: register)
        service.call
        if service.success?
          redirect_to @list, notice: "Correo enviado exitosamente a #{email}"
          return
        else
          redirect_to @list, alert: "Error al enviar correo: #{service.errors.join(", ")}"
          return
        end
      else
        redirect_to @list, alert: "Registro no encontrado o sin email"
        return
      end
    else
      # Envío masivo
      @list.registers.where.not(emails: [nil, ""]).find_each do |register|
        email = register.emails.split(",").first.strip
        next if email.blank?
        service = EmailCampaignService.new(email: email, subject: subject, body: body, register: register)
        service.call
        count += 1 if service.success?
      end
      redirect_to @list, notice: "Campaña completada. Se enviaron #{count} correos."
    end
  end

  def new
    @list = List.new
  end

  def edit
  end

  def create
    @list = List.new(list_params)
    respond_to do |format|
      if @list.save
        format.html { redirect_to @list, notice: "List was successfully created." }
        format.json { render :show, status: :created, location: @list }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @list.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @list.update(list_params)
        format.html { redirect_to @list, notice: "List was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @list }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @list.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @list.destroy!
    respond_to do |format|
      format.html { redirect_to lists_path, notice: "List was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def set_list
    @list = List.find(params.expect(:id))
  end

  def list_params
    params.expect(list: [ :name, :location ])
  end
end

