# frozen_string_literal: true

# Alfalfa: past DocuSeal bestanden in het image aan. Elke vervanging controleert
# of de verwachte tekst precies een keer voorkomt; anders stopt de build, zodat
# een nieuwe DocuSeal versie nooit half aangepast online komt.
BRAND = "ENV.fetch('BRAND_NAME', 'Alfalfa')"
OLD_TITLE = "(signed_in? ? 'DocuSeal' : 'DocuSeal | Open Source Document Signing')"

def patch(path, from, to)
  file = File.join('/app', path)
  text = File.read(file)
  count = from.is_a?(Regexp) ? text.scan(from).size : text.scan(Regexp.new(Regexp.escape(from))).size
  abort "patch: #{from.inspect} komt #{count} keer voor in #{path}, verwacht 1" unless count == 1
  File.write(file, text.sub(from) { to })
end

def check(path, snippet)
  return if File.read(File.join('/app', path)).include?(snippet)

  abort "patch: #{snippet.inspect} niet gevonden in #{path}"
end

# Paginatitel, beschrijving en link previews
patch 'app/views/shared/_meta.html.erb', OLD_TITLE, BRAND
patch 'app/views/layouts/_head_tags.html.erb', OLD_TITLE, BRAND
patch 'app/views/shared/_meta.html.erb', '<meta property="og:site_name" content="DocuSeal">',
      "<meta property=\"og:site_name\" content=\"<%= #{BRAND} %>\">"
patch 'app/views/shared/_meta.html.erb', /content_for\(:html_description\) \|\| '[^']*'/,
      "content_for(:html_description) || #{BRAND}"
patch 'app/views/shared/_meta.html.erb', %(<meta name="twitter:creator" content="@docusealco">\n), ''
patch 'app/views/shared/_meta.html.erb', %(<meta name="twitter:site" content="@docusealco">\n), ''

# Menu: Console en Ask AI (links naar docuseal.com) en de melding over de mobiele app
patch 'app/views/shared/_navbar.html.erb', '<% if !Docuseal.demo? && can?(:manage, EncryptedConfig) %>', '<% if false %>'
patch 'app/views/shared/_navbar.html.erb', "<% if Docuseal.multitenant? || current_user.role == 'superadmin' %>",
      '<% if false %>'
patch 'app/views/shared/_navbar.html.erb', "<%= render 'shared/mobile_app_alert' if ",
      "<%= render 'shared/mobile_app_alert' if false && "

# Instellingen: blok met GitHub, Discord, AI assistent en support e-mail van DocuSeal
patch 'app/views/shared/_settings_nav.html.erb', '<% if Docuseal.multitenant? || cannot?(:manage, :tenants) %>',
      '<% if false %>'

# Instellingen: Plans (Pro) en Console (docuseal.com)
patch 'app/views/shared/_settings_nav.html.erb',
      '<% if !Docuseal.demo? && !turbo_native_app? && can?(:manage, EncryptedConfig) && ' \
      '(current_user != true_user || !current_account.linked_account_account) %>',
      '<% if false %>'
patch 'app/views/shared/_settings_nav.html.erb',
      "<% unless turbo_native_app? %>\n            <li>\n              <%= link_to Docuseal.multitenant? ? console_redirect_index_path(",
      "<% if false %>\n            <li>\n              <%= link_to Docuseal.multitenant? ? console_redirect_index_path("

# Na de eerste setup niet naar de DocuSeal nieuwsbrief, maar naar het dashboard
patch 'app/controllers/setup_controller.rb', 'redirect_to newsletter_path', 'redirect_to root_path'

# Homepage voor niet-ingelogde bezoekers: naar het inlogscherm in plaats van de DocuSeal reclamepagina
patch 'app/controllers/dashboard_controller.rb', "    render 'pages/landing'\n", "    redirect_to new_user_session_path\n"

# Controle voor config/initializers/zz_alfalfa_branding.rb
check 'lib/docuseal.rb', "  def product_name\n    PRODUCT_NAME\n  end"
check 'lib/submissions/generate_audit_trail.rb', '    def add_logo(column, _submission = nil)'
check 'lib/submissions/generate_audit_trail.rb', "    def sign_reason\n      'Signed with DocuSeal.com'"
check 'lib/submissions/generate_result_attachments.rb', "SIGN_REASON = 'Signed with DocuSeal.com'"
check 'lib/pdf_icons.rb', "PATH = Rails.root.join('lib/pdf_icons')"

puts 'patch: alle aanpassingen gelukt'
