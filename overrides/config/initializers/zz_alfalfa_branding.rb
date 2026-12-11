# frozen_string_literal: true

# Alfalfa: eigen naam in e-mails, PDF's, certificaat, app manifest en 2FA,
# in plaats van DocuSeal. De "Powered by DocuSeal" regel in de schermen blijft.
Rails.application.config.after_initialize do
  brand = ENV.fetch('BRAND_NAME', 'Alfalfa')

  Docuseal.singleton_class.prepend(Module.new do
    define_method(:product_name) { brand }
  end)

  Submissions::GenerateAuditTrail.singleton_class.prepend(Module.new do
    define_method(:sign_reason) { "Signed with #{brand}" }

    define_method(:add_logo) do |column, _submission = nil|
      column.image(PdfIcons.logo_io, width: 40, height: 40, position: :float)
      column.formatted_text([{ text: brand }],
                            font_size: 20,
                            font: [Submissions::GenerateAuditTrail::FONT_NAME, { variant: :bold }],
                            width: 200,
                            padding: [5, 0, 0, 8],
                            position: :float, text_align: :left)
    end
  end)

  Submissions::GenerateResultAttachments.send(:remove_const, :SIGN_REASON)
  Submissions::GenerateResultAttachments.const_set(:SIGN_REASON, "Signed with #{brand}")
end
