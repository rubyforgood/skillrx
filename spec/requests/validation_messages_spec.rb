require "rails_helper"

# Validation messages are designed copy (config/locales/en.yml; docs/design/design.md, "Error
# messages"): each says what to do, once, under its field and in the summary.
RSpec.describe "Validation messages", type: :request do
  let(:admin) { create(:user, :admin) }

  let!(:provider) { create(:provider) }

  before { sign_in(admin) }

  it "tells you what to enter on the topic form, once per field" do
    post topics_path, params: { topic: { title: "", language_id: "", provider_id: provider.id } }

    expect(response).to have_http_status(:unprocessable_content)
    body = Nokogiri::HTML(response.body)
    expect(body.at_css(".error-summary h2").text).to eq("There is a problem")
    expect(body.css(".error-summary li").map(&:text)).to eq([ "Enter a title", "Choose a language" ])
    expect(body.at_css("#topic_title_error").text).to eq("Enter a title")
    expect(body.at_css("#topic_language_id_error").text).to eq("Choose a language")
    expect(response.body).not_to include("can't be blank")
    expect(response.body).not_to include("must exist")
  end

  it "shows the summary, the outline and the message on a failed language save" do
    post languages_path, params: { language: { name: "" } }

    expect(response).to have_http_status(:unprocessable_content)
    body = Nokogiri::HTML(response.body)
    expect(body.at_css(".error-summary h2").text).to eq("There is a problem")
    expect(body.css(".error-summary li").map(&:text)).to eq([ "Enter a name" ])
    expect(body.at_css(".form-field--invalid #language_name")).to be_present
    expect(body.at_css("#language_name_error").text).to eq("Enter a name")
  end

  it "doesn't say a language was updated when it wasn't" do
    language = create(:language)
    patch language_path(language), params: { language: { name: "" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(language.reload.name).to be_present
    expect(Nokogiri::HTML(response.body).at_css("#language_name_error").text).to eq("Enter a name")
  end

  it "lists a beacon's problems in the form's order" do
    post beacons_path, params: { beacon: { name: "", language_id: "", region_id: "" } }

    expect(Nokogiri::HTML(response.body).css(".error-summary li").map(&:text)).to eq([ "Enter a name", "Choose a language", "Choose a region" ])
  end

  it "outlines the user form's Providers list in red when none is chosen" do
    post users_path, params: { user: { email: "new@example.com", password: "password123", provider_ids: [ "" ] } }

    body = Nokogiri::HTML(response.body)
    expect(body.at_css("fieldset#providers.form-field--invalid .checklist")).to be_present
  end

  it "shows the problem on a failed tag save instead of crashing" do
    tag = create(:tag)
    patch tag_path(tag), params: { tag: { name: "", cognates_list: [ "" ] } }

    expect(response).to have_http_status(:unprocessable_content)
    body = Nokogiri::HTML(response.body)
    expect(body.at_css(".error-summary h2").text).to eq("There is a problem")
    expect(body.at_css(".form-field--invalid #tag_name")).to be_present
  end
end
