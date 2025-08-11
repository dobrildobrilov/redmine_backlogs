class ConvertSerializedFieldsToJson < ActiveRecord::Migration[7.2]
  def up
    say_with_time "Converting stories and burndown fields from YAML to JSON" do
      RbSprintBurndown.find_each(batch_size: 100) do |record|
        begin
          stories = record.read_attribute(:stories)
          burndown = record.read_attribute(:burndown)

          # Parse YAML if the value is a string
          stories = YAML.safe_load(stories, aliases: true) if stories.is_a?(String)
          burndown = YAML.safe_load(burndown, aliases: true) if burndown.is_a?(String)

          # Ensure valid types
          stories = [] unless stories.is_a?(Array)
          burndown = {} unless burndown.is_a?(Hash)

          # Save back (Rails will cast to JSON for json/jsonb column types)
          record.update_columns(
            stories: stories,
            burndown: burndown
          )
        rescue => e
          Rails.logger.warn "Skipping RbSprintBurndown #{record.id}: #{e.message}"
        end
      end
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Cannot convert JSON back to YAML"
  end
end

