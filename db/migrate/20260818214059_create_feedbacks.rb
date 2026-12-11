class CreateFeedbacks < ActiveRecord::Migration[8.1]
  def change
    create_table :feedbacks do |t|
      t.string :title
      t.text :description
      t.string :status
      t.string :category
      t.string :ai_suggested_category
      t.decimal :ai_confidence

      t.timestamps
    end
  end
end
