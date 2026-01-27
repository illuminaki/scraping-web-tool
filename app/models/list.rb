# frozen_string_literal: true

class List < ApplicationRecord
  has_many :registers, dependent: :destroy

  validates :name, presence: true
end
