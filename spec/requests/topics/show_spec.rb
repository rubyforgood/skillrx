require "rails_helper"

describe "Topics", type: :request do
  describe "GET /topics/:id" do
    let(:user) { create(:user) }
    let(:topic) { create(:topic) }

    before { sign_in(user) }

    it "renders a successful response" do
      get topic_path(topic)

      expect(response).to be_successful
    end

    it "shows status and facts in the header, tags under the description and the UID in the meta line" do
      provider = create(:provider, name: "Ministry of Health")
      topic = create(:topic, :tagged, provider:, published_at: Date.new(2026, 11, 1), uid: "abc-123")
      get topic_path(topic)

      page = Capybara.string(response.body)
      expect(page).to have_css(".page-header-title rfg-status-pill", text: "Active")
      expect(page).to have_css(".page-header p", text: /Ministry of Health · .+ · Published November 2026/)
      expect(page).to have_css("section[aria-labelledby=topic-description] .topic-tags .chip", text: topic.tags.first.name)
      expect(page).to have_css(".record-meta code", text: "abc-123")
      expect(page).to have_css("button[aria-label='Copy UID']", text: "Copy")
      expect(page).to have_no_css("h2", text: "Details")
    end

    context "with a document attached" do
      before do
        topic.documents.attach(Rails.root.join("test/fixtures/images/logo_ruby_for_good.png"))
      end

      it "displays a link to the document" do
        get topic_path(topic)

        expect(response.body).to include("logo_ruby_for_good.png")
      end

      it "shows the file size in sentence case" do
        topic.documents.first.blob.update!(byte_size: 37)
        get topic_path(topic)

        expect(response.body).to include("37 bytes")
      end
    end
  end
end
