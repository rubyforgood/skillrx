require "rails_helper"

# A user's providers: rows with a Change link on their page, plain text in the list, a checkbox list
# on the form (docs/design/design.md, "Record pages"; decisions.md, 2026-11-30).
RSpec.describe "User providers", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:page) { Capybara.string(response.body) }
  let(:clinic) { create(:provider, name: "Community health clinic", provider_type: "ngo") }
  let(:ministry) { create(:provider, name: "Ministry of Health", provider_type: "government") }
  let(:contributor) { create(:user).tap { |user| user.update!(providers: [ ministry, clinic ]) } }

  before { sign_in(admin) }

  it "lists a contributor's providers as rows with type, topic count and a Change link" do
    create(:topic, provider: ministry)
    get user_path(contributor)

    expect(page).to have_css("#user-providers", text: "Providers")
    expect(page.all("section[aria-labelledby=user-providers] .people li a").map(&:text)).to eq([ "Community health clinic", "Ministry of Health" ])
    expect(page).to have_css(".people li", text: "government · 1 topic")
    expect(page).to have_link("Change", href: edit_user_path(contributor, anchor: "providers"))
    expect(page).to have_no_css(".chip")
    expect(page).to have_no_text("Role")
  end

  it "says an administrator has every provider, with nothing to change" do
    get user_path(admin)
    expect(page).to have_text("All providers. Administrators can see and edit every provider's topics")
    expect(page).to have_no_link("Change")
  end

  it "shows providers as plain text in the users list" do
    contributor
    get users_path
    expect(page).to have_css("td", text: "Community health clinic, Ministry of Health")
    expect(page).to have_no_css("td .chip")
  end

  describe "the form" do
    it "lists every provider as a checkbox with its type and topic count" do
      clinic
      get edit_user_path(contributor)

      expect(page).to have_css("fieldset#providers legend", text: "Providers")
      expect(page).to have_css("input[type=checkbox][name='user[provider_ids][]'][value='#{ministry.id}'][checked]")
      expect(page).to have_css(".checklist-item", text: "Community health clinic")
      expect(page).to have_css(".checklist-meta", text: "ngo · 0 topics")
      expect(page).to have_link("Add a provider", href: new_provider_path)
      expect(page).to have_no_css("input[type=search]")
    end

    it "adds a filter once there are more than eight providers" do
      create_list(:provider, 9)
      get edit_user_path(contributor)
      expect(page).to have_css("input[type=search][aria-label='Filter providers']")
    end

    it "saves the boxes that are checked" do
      patch user_path(contributor), params: { user: { email: contributor.email, provider_ids: [ "", clinic.id ] } }
      expect(contributor.reload.providers).to eq([ clinic ])
    end

    it "says at the field when a contributor has none" do
      patch user_path(contributor), params: { user: { email: contributor.email, provider_ids: [ "" ] } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(page).to have_css("fieldset#providers.form-field--invalid #user_provider_ids_error", text: "Choose at least one provider")
    end
  end
end
