require "rails_helper"

# shared/_record_meta renders times in UTC; the local-time controller shows them in the viewer's
# own time zone (docs/design/design.md, "Record pages").
RSpec.describe "Record meta line", type: :system do
  let(:admin) { create(:user, :admin) }

  def emulate_time_zone(zone)
    page.driver.browser.execute_cdp("Emulation.setTimezoneOverride", timezoneId: zone)
  end

  before { login_as(admin) }

  it "shows a user's times in the viewer's time zone" do
    user = create(:user, created_at: Time.utc(2026, 11, 25, 19, 21), updated_at: Time.utc(2026, 11, 25, 19, 21))
    emulate_time_zone("America/New_York")
    wait_and_visit user_path(user)

    meta = find(".record-meta")
    expect(meta).to have_text("Added Nov 25, 2026 at 2:21 PM")
    expect(meta).to have_no_text("UTC")
    expect(meta.first("time")[:title]).to eq("November 25, 2026 at 2:21 PM EST")
  end

  it "shows a provider's date in the viewer's time zone, even when that's the next day" do
    provider = create(:provider, created_at: Time.utc(2026, 11, 25, 20), updated_at: Time.utc(2026, 11, 25, 20))
    emulate_time_zone("Asia/Tokyo")
    wait_and_visit provider_path(provider)

    expect(find(".record-meta")).to have_text("Added Nov 26, 2026")
  end
end
