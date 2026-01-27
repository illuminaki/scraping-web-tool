class CampaignMailer < ApplicationMailer
  default from: ENV.fetch("BREVO_SENDER_EMAIL", "contacto@midominio.com")

  def campaign_email(to:, subject:, body:, image_url: nil)
    @body = body
    @image_url = image_url

    mail(to: to, subject: subject)
  end
end
