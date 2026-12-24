class Batch < ApplicationRecord
  acts_as_tenant :account
  enum :bucket, {
    archive: 0,
    bucket_1: 1,
    bucket_2: 2,
    bucket_3: 3,
    bucket_4: 4,
    bucket_5: 5,
    bucket_6: 6
  }, default: :archive

  validates_presence_of :name
  validates_uniqueness_to_tenant :name, case_sensitive: false
  validates_uniqueness_to_tenant :website, case_sensitive: false, allow_blank: true
  validates :people_count, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  has_many :batches_contacts
  has_and_belongs_to_many :contacts, touch: true
  has_and_belongs_to_many :group_labels, touch: true
  has_many :notes, dependent: :destroy
  has_many :events, class_name: 'Event', foreign_key: 'trackable', dependent: :destroy

  normalizes :name, with: ->(value) { value&.strip }
  normalizes :website, with: ->(value) { value&.strip }

  def self.default_bucket_names
    @default_bucket_names ||= begin
      names = { 'archive' => 'Archive' }
      non_archive_keys = buckets.keys - ['archive']

      non_archive_keys.each_with_index do |bucket_key, index|
        names[bucket_key] = "bucket_#{index + 1}"
      end

      names
    end
  end

  def self.bucket_names_for(account)
    overrides = Preference.group_bucket_names(account)
    default_bucket_names.merge(overrides.slice(*buckets.keys))
  end

  def self.query(params, includes = nil)
    return [] if params.empty?

    BatchQuery.new(self.includes(includes), params).filter
  end

  def self.sample
    attributes = %w[Account City State Website Linkedin Size]

    CSV.generate(headers: true) do |csv|
      csv << attributes
    end
  end

  def self.import(file, current_user)
    batches = []
    default_bucket = 'bucket_1'
    existing_names = Batch.pluck(:name).filter_map { |existing_name| existing_name&.downcase }

    CSV.foreach(file.path, headers: true) do |row|
      name = row['Account']&.strip
      next if name.blank?
      next if existing_names.include?(name.downcase)

      existing_names << name.downcase

      batches << Batch.new(
        account: current_user.account,
        name: name,
        website: row['Website']&.strip,
        linkedin: row['Linkedin']&.strip,
        city: row['City']&.strip,
        state: row['State']&.strip,
        people_count: row['Size']&.strip,
        bucket: default_bucket
      )
    end

    batches
  end

  def self.save_all(batches)
    batches.count(&:save)
  end

  def self.archived_by_date(account_id)
    latest_archive_events = Event.unscoped
      .where(account_id: account_id, action: "update_bucket", eventable_type: "Batch")
      .select(:eventable_id, "MAX(created_at) AS archived_at")
      .group(:eventable_id)

    where(bucket: :archive)
      .joins("LEFT JOIN (#{latest_archive_events.to_sql}) archived_batches ON archived_batches.eventable_id = batches.id")
      .order(Arel.sql("COALESCE(archived_batches.archived_at, batches.updated_at) DESC"))
  end

  def archived_at
    Event.where(eventable: self, action: "update_bucket").order(created_at: :desc).first&.created_at || updated_at
  end
end
