module ImportReportsHelper
  TONES = { "completed" => "success", "failed" => "danger", "pending" => "neutral", "planned" => "info" }.freeze

  def import_status_pill(report)
    tag.send(:"rfg-status-pill", report.status.to_s.humanize, tone: TONES.fetch(report.status.to_s, "neutral"))
  end

  # In the viewer's time zone, with the zone shown ("Nov 25, 2026 at 2:21 PM ET"): an import's
  # times are compared with when someone ran it. Rendered in UTC; the local-time controller rewrites it.
  def import_time(time, blank)
    return tag.span(blank, class: "muted") unless time

    utc = time.utc
    tag.time(utc.strftime("%b %-d, %Y at %-l:%M %p UTC"), datetime: utc.iso8601,
             data: { controller: "local-time", local_time_with_time_value: true, local_time_show_zone_value: true })
  end
end
