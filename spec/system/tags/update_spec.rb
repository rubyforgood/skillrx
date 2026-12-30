require "rails_helper"

RSpec.describe "Updating a Tag", type: :system do
  let(:user) { create(:user, :admin) }
  let(:tag) { create(:tag, name: "Cold") }
  let(:cognate) { create(:tag, name: "Nasopharyngitis") }

  before do
    login_as(user)
    create(:tag_cognate, tag: tag, cognate: cognate)
    create(:provider)
  end

  context "as an Admin" do
    let(:topic) { create(:topic, :tagged) }

    before do
      topic.tags.first.update(name: "Rhinopharyngitis")
    end

    it "updates the tag" do
      wait_and_visit(edit_tag_path(tag.id))
      fill_in "Name", with: "Common Cold"
      enter_and_choose_tag("Rhinopharyngitis")
      find("body").click

      click_button "Save tag"
      visit(tag_path(tag))
      expect(page).to have_text("Common Cold")
      expect(page).to have_text("Nasopharyngitis")
      expect(page).to have_text("Rhinopharyngitis")
    end

    context "when the cognate entered doesn't already exist" do
      it "shows an error" do
        wait_and_visit(edit_tag_path(tag.id))

        within "div[data-controller='select-tags']" do
          tag_input = find(".ts-control input")
          tag_input.click
          tag_input.send_keys("URTI")

          # The list is rendered on <body>, outside the field.
          expect(page.document).to have_css(".no-results", text: "No results found", visible: true)
        end
      end
    end
  end
end
