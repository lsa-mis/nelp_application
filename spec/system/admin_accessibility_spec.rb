# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin accessibility', type: :system do
  before { sign_in create(:admin_user) }

  it 'tabs through enabled Message commands and applies formatting with Enter and Space' do
    visit edit_admin_static_page_path(create(:static_page))
    buttons = all('trix-toolbar button:enabled', minimum: 1)
    find_field('Location').send_keys(:tab)
    buttons.each do |button|
      expect(button).to match_css(':focus-visible')
      page.send_keys(:tab)
    end
    expect(page).to have_css('trix-editor:focus')
    page.send_keys(:tab)
    expect(page).to have_css('input[type="submit"]:focus')

    %i[enter space].each do |key|
      find_field('Location').send_keys(:tab)
      expect(page).to have_css('[data-trix-attribute="bold"]:focus')
      page.send_keys(key)
      editor = find('trix-editor:focus')
      editor.send_keys('x')
    end
    expect(find('trix-editor strong').text).to eq('x')
    expect(find('trix-editor').text).to eq('xx')
  end

  it 'opens the attachment picker from the Message toolbar with the keyboard' do
    visit edit_admin_static_page_path(create(:static_page))
    picker = 'input[type="file"]'
    expect(page).to have_no_css(picker, visible: :all)
    find('[data-trix-action="attachFiles"]').send_keys(:space)
    expect(page).to have_css(picker, visible: :all)
  end

  it 'names each date part and saves the selected opening and closing times' do
    setting = create(:program_setting)
    visit edit_admin_program_setting_path(setting)
    ['Program open', 'Program close'].each do |group|
      %w[year month day hour minute].each { |unit| expect(page).to have_select("#{group} #{unit}") }
    end
    select '17', from: 'Program open minute'
    select '43', from: 'Program close minute'
    find('input[type="submit"]').click
    expect(page).to have_current_path(admin_program_setting_path(setting))
    expect(setting.reload.program_open.min).to eq(17)
    expect(setting.program_close.min).to eq(43)
  end
end
