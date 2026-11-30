module TaggingHelpers
  # Enter and selects a tag in a form using the select-tags Stimulus controller
  #
  # @param tag_name [String] the name of the tag to be selected
  #
  # @example
  #   enter_and_choose_tag("ruby") # Enters the tag "ruby" in the form
  #
  # @note This helper assumes the presence of a Stimulus controller 'select-tags'
  #       which renders a specific DOM structure using TomSelect
  def enter_and_choose_tag(tag_name)
    within "div[data-controller='select-tags']" do
      # TomSelect creates a .ts-wrapper with a .ts-control input
      tag_input = find(".ts-control input")
      tag_input.click
      tag_input.fill_in(with: tag_name)
      # Wait for TomSelect to show the match before pressing Enter, as a person would. Pressed
      # earlier, Enter submits the form instead and nothing is chosen. The list is rendered on
      # <body> (dropdownParent), outside this field, so look for it in the whole page.
      expect(page.document).to have_css(".ts-dropdown .option, .ts-dropdown .create", text: tag_name, wait: 5)
      tag_input.send_keys(:enter)
    end
  end

  # Verifies that specific tags are present in a topic's detail page
  #
  # @param title [String] the title of the topic to check
  # @param expected_tags [Array<String>] list of tags that should be present
  #
  # @example
  #   verify_tags_in_topic_page("My Ruby Topic", ["ruby", "programming"])
  #
  # @note This helper navigates to the topic's show page for verification
  #       as tags are only visible in the detail view
  def verify_tags_in_topic_page(title, expected_tags)
    wait_and_visit(topic_path(Topic.find_by(title: title)))
    expected_tags.each do |tag|
      expect(page).to have_text(tag)
    end
  end
end
