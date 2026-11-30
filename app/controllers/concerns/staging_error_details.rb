# TEMPORARY (2026-11-30): on staging only, a signed-in administrator who hits a crash (a 500) sees the
# error's class, message and the app lines it came from, instead of "Something went wrong". Added to
# find why region pages fail on staging, where we can't read the logs. Remove once that's fixed.
# Everyone else, every other environment, and every non-500 error (not found and so on) is unchanged:
# the error is re-raised and Rails handles it as before.
module StagingErrorDetails
  extend ActiveSupport::Concern

  included do
    rescue_from StandardError, with: :show_staging_error_details
  end

  private

  def show_staging_error_details(error)
    raise error unless Rails.env.staging? && Current.user&.is_admin? &&
      ActionDispatch::ExceptionWrapper.status_code_for_exception(error.class.name) == 500

    Rails.logger.error("[staging error details] #{error.class}: #{error.message}")
    app_lines = Rails.backtrace_cleaner.clean(error.backtrace || []).first(15)
    details = [
      "#{error.class}: #{error.message}",
      ("Caused by #{error.cause.class}: #{error.cause.message}" if error.cause),
      "",
      "#{request.method} #{request.path}",
      "",
      *app_lines,
    ].compact.join("\n")
    render html: helpers.tag.div(class: "page") {
      helpers.safe_join([
        helpers.tag.h1("Error details (staging only)"),
        helpers.tag.p("Copy everything below and send it to the team. Only administrators on staging see this page."),
        helpers.tag.pre(details, class: "surface p-4 overflow-x-auto whitespace-pre-wrap text-sm"),
      ])
    }, layout: true, status: :internal_server_error
  end
end
