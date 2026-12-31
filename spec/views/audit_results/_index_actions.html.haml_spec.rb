require 'rails_helper'

describe "audit_results/_index_actions.html.haml", :type => :view do
  it 'links' do
    allow(controller).to receive(:current_ability).and_return(Ability.new(create(:admin)))
    render

    FileContentType.where.not(name: 'New Inventory').each do |file_type|
      expect(rendered).to have_button(file_type.name)
    end
  end

  # TTPLAT-3132: the partial must render once the legacy Asset model is deleted
  # (TTPLAT-3067). The ability grants only create on TransamAssetRecord, so the
  # buttons show only if the partial asks about the survivor class. hide_const
  # alone is not enough here: the autoloader would still find core's asset.rb,
  # so the file lookup is blocked too, giving production's NameError.
  it 'links with Asset hidden, for a user who can create a TransamAssetRecord' do
    ability = Object.new.extend(CanCan::Ability)
    ability.can :create, TransamAssetRecord
    allow(controller).to receive(:current_ability).and_return(ability)
    hide_const('Asset')
    allow(ActiveSupport::Dependencies).to receive(:search_for_file).and_wrap_original do |m, path_suffix|
      path_suffix == 'asset' ? nil : m.call(path_suffix)
    end
    render

    file_types = FileContentType.active.where.not(name: 'New Inventory')
    expect(file_types).not_to be_empty
    file_types.each do |file_type|
      expect(rendered).to have_button(file_type.name)
    end
  end
end
