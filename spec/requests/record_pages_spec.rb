require "rails_helper"

# Record pages are one column (docs/design/design.md, "Record pages"; decisions.md, 2026-11-30).
RSpec.describe "Record pages", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:page) { Capybara.string(response.body) }

  before { sign_in(admin) }

  shared_examples "a one-column record page" do
    it "has no side column and no stacked labels" do
      expect(page).to have_css(".record-column")
      expect(response.body).not_to include("grid-2")
      expect(response.body).not_to include("details--stacked")
    end
  end

  describe "beacon" do
    let(:beacon) { create(:beacon, api_key_prefix: "28c93008") }

    before { get beacon_path(beacon) }

    it_behaves_like "a one-column record page"

    it "shows the status beside the name and the key as one row, main action last" do
      expect(page).to have_css(".page-header-title rfg-status-pill")
      expect(page).to have_css(".key-row-key code", text: "28c93008")
      buttons = page.all(".key-row .button").map { |b| b[:value] || b.text }
      expect(buttons).to eq([ "Revoke key", "Regenerate key" ])
      expect(page).to have_css(".key-row .button-ghost-danger", text: "Revoke key")
    end

    it "links to the beacon's region" do
      expect(page).to have_link(beacon.region.name, href: region_path(beacon.region))
    end

    context "when the key is revoked" do
      let(:beacon) { create(:beacon, :revoked) }

      it "says when and offers only Regenerate" do
        expect(page).to have_css(".key-row-key p", text: /Revoked .+ Regenerate a key/)
        expect(page.all(".key-row .button").map { |b| b[:value] || b.text }).to eq([ "Regenerate key" ])
      end
    end
  end

  describe "region" do
    let(:region) { create(:region) }
    let!(:beacons) { create_list(:beacon, 2, region:) }

    before do
      create(:beacon) # another region's
      get region_path(region)
    end

    it_behaves_like "a one-column record page"

    it "lists the region's own beacons" do
      expect(page).to have_css("#region-beacons", text: "Beacons")
      expect(page).to have_css("section[aria-labelledby=region-beacons] li", count: 2)
      beacons.each { |b| expect(page).to have_link(b.name, href: beacon_path(b)) }
      expect(page).to have_css(".record-meta", text: /Added .+ Last updated/m)
    end
  end

  describe "tag" do
    let(:tag) { create(:tag) }

    before do
      create(:tag_cognate, tag:)
      get tag_path(tag)
    end

    it_behaves_like "a one-column record page"

    it "shows cognates in their own card and doesn't repeat the topic count" do
      expect(page).to have_css("section[aria-labelledby=tag-cognates] .chip", text: tag.cognates_tags.first.name)
      expect(page).to have_no_text("Used on")
      expect(page).to have_css(".record-meta")
    end
  end

  describe "import report" do
    let(:report) { ImportReport.create!(import_type: "topics_csv", status: :failed, summary_stats: { topics_created: 0 }) }

    before { get import_report_path(report) }

    it_behaves_like "a one-column record page"

    it "shows the status beside the title, timing in a row, and the summary" do
      expect(page).to have_css(".page-header-title rfg-status-pill", text: "Failed")
      expect(page.all(".facts dt").map(&:text)).to eq(%w[Created Started Finished])
      expect(page).to have_css("section[aria-labelledby=import-summary] .details dt", text: "Topics created")
    end

    it "lists errors in one column, not a table" do
      report.import_errors.create!(error_type: "missing_file", file_name: "a-very-long-file-name-" * 4 + ".pdf", error_message: "File listed in the CSV was not found in the upload")
      get import_report_path(report)
      expect(page).to have_no_css("section[aria-labelledby=import-errors] table")
      expect(page).to have_css(".import-errors li .import-error-type", text: "Missing file")
      expect(page).to have_css(".import-error-facts code", text: "a-very-long-file-name-")
    end
  end

  describe "lists" do
    it "links each provider's regions" do
      provider = create(:provider)
      region = create(:region)
      provider.regions << region
      get providers_path
      expect(page).to have_css(".chip a[href='#{region_path(region)}']", text: region.name)
    end

    it "links each beacon's region" do
      beacon = create(:beacon)
      get beacons_path
      expect(page).to have_css(".row-meta a[href='#{region_path(beacon.region)}']", text: beacon.region.name)
    end
  end
end
