require "rails_helper"

RSpec.describe CsvGenerator::TopicTags do
  subject { described_class.new(language) }

  let(:language) { create(:language) }
  let(:header) { "TopicID,TagID\n" }

  it "generates empty csv" do
    expect(subject.perform).to eq(header)
  end

  context "when tagged topics exist" do
    let!(:topic) { create(:topic, :tagged, language:) }
    let(:data) do
      header.tap do |csv|
        topic.taggings.sort_by(&:tag_id).each do |tagging|
          csv << "#{topic.id},#{tagging.tag.id}\n"
        end
      end
    end

    it "generates csv with topic tag info" do
      expect(subject.perform).to eq(data)
    end
  end

  context "when topic exists but archived" do
    let!(:topic) { create(:topic, :tagged, :archived, language:) }

    it "generates empty csv" do
      expect(subject.perform).to eq(header)
    end
  end

  context "when topic does not belong to language" do
    let(:other_language) { create(:language) }
    let!(:topic) { create(:topic, :tagged, language: other_language) }

    it "generates empty csv" do
      expect(subject.perform).to eq(header)
    end
  end

  context "when an older topic was updated after a newer one" do
    let!(:older) { create(:topic, :tagged, language:) }
    let!(:newer) { create(:topic, :tagged, language:) }

    before { older.update!(title: "Renamed") }

    it "lists rows by topic ID" do
      expect(subject.perform.lines.drop(1).map { |line| line.split(",").first.to_i }).to eq([ older.id, newer.id ])
    end
  end
end
