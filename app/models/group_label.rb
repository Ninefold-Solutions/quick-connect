class GroupLabel < ApplicationRecord
  before_save :set_default
  acts_as_tenant :account

  validates_presence_of :name
  validates_uniqueness_to_tenant :name, case_sensitive: false

  has_and_belongs_to_many :batches, touch: true

  normalizes :name, with: ->(value) { value&.strip }

  protected

  def set_default
    self.color = "gray" if color.blank?
  end
end
