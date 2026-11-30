require "rails_helper"

# TEMPORARY, with StagingErrorDetails: remove both together.
RSpec.describe "Staging error details", type: :request do
  let(:region) { create(:region) }

  before do
    allow_any_instance_of(RegionsController).to receive(:show).and_raise(NoMethodError, "undefined method 'boom' for nil")
  end

  context "on staging" do
    before { allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new("staging")) }

    it "shows an administrator the error" do
      sign_in(create(:user, :admin))
      get region_path(region)

      expect(response).to have_http_status(:internal_server_error)
      expect(response.body).to include("<h1>Error details (staging only)</h1>")
      expect(response.body).to include("NoMethodError: undefined method &#39;boom&#39; for nil")
      expect(response.body).to include("GET /regions/#{region.id}")
    end

    it "leaves not-found errors alone" do
      sign_in(create(:user, :admin))
      get region_path(id: 0)
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("<h1>Error details (staging only)</h1>")
    end
  end

  it "does nothing outside staging" do
    sign_in(create(:user, :admin))
    expect { get region_path(region) }.to raise_error(NoMethodError)
  end
end
