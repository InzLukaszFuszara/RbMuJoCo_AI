# frozen_string_literal: true

require 'uri'
require 'yaml'

# Reads the built page exactly as a person sees it.
module TutorialPage
  ROOT = File.expand_path('../..', __dir__)
  DIST = File.join(ROOT, 'docs')
  # On Windows the path starts with a drive, and the address with one more slash.
  INDEX = "file:///#{DIST.delete_prefix('/')}/index.html".freeze

  # Opening the same file with another hash does not reload the page, so it goes through an empty one.
  def open_page(hash = '')
    visit 'about:blank'
    visit "#{INDEX}#{hash}"
  end

  # Texts of the blocks of one kind: +file+, +shell+, +run+, +output+, +from+, +to+ or +exercise-output+.
  def blocks(kind)
    page.evaluate_script(<<~JS, kind)
      [...document.querySelectorAll(`[data-kind="${arguments[0]}"]`)]
        .map((block) => ({ file: block.dataset.file, text: block.querySelector('pre').textContent }))
    JS
  end

  def block(kind) = blocks(kind).first.fetch('text')

  def step_texts
    page.evaluate_script("[...document.querySelectorAll('.step')].map((step) => step.querySelector('p').textContent)")
  end

  # Name and content of every file, joined from the fragments in the order of the steps.
  def files_from_steps
    blocks('file').each_with_object(Hash.new('')) { |part, files| files[part['file']] += part['text'] }.to_h
  end

  # Path of a file from the page, for example of a picture.
  def local_path(address) = URI(address).path.sub(%r{\A/(?=[A-Z]:/)}, '')

  # What Ctrl+V puts into an empty text field.
  def paste
    page.execute_script("document.body.append(Object.assign(document.createElement('textarea'), { id: 'paste' }))")
    find_by_id('paste').click
    page.driver.browser.page.command('Input.dispatchKeyEvent', type: 'keyDown', key: 'v', commands: ['paste'])
    find_by_id('paste').value
  end

  def show_solution
    click_button(class: 'btn-outline-primary') unless page.has_css?('[data-solution]', wait: 0)
  end

  # Tutorials from the source files, by id.
  def sources
    Dir["#{ROOT}/tutorials/content/*.yml"].to_h { |path| [File.basename(path, '.yml'), YAML.load_file(path)] }
  end
end
