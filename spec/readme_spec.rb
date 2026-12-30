require 'spec_helper'
require 'open3'
require 'rbconfig'

# Writes the README's Liquid files to a theme directory and runs its RSpec examples there.
RSpec.describe 'README examples' do
  readme = File.read(File.expand_path('../README.md', __dir__))
  blocks = readme.scan(/^```(ruby|liquid)\n(.*?)^```$/m)
  files = blocks.filter_map { |lang, code| [code[/\A<!-- (\S+) -->/, 1], code] if lang == 'liquid' }
  examples = blocks.filter_map { |lang, code| code if lang == 'ruby' && code.include?('RSpec.describe') }

  it 'finds the examples' do
    expect(files).not_to be_empty
    expect(examples).not_to be_empty
  end

  examples.each do |code|
    it "runs #{code[/RSpec\.describe (.+) do/, 1]}" do
      Dir.mktmpdir do |dir|
        files.each do |path, content|
          FileUtils.mkdir_p(File.dirname(File.join(dir, path)))
          File.write(File.join(dir, path), content)
        end
        File.write(File.join(dir, 'example_spec.rb'), code)
        lib = File.expand_path('../lib', __dir__)
        output, status = Open3.capture2e(RbConfig.ruby, '-I', lib, '-S', 'rspec', '-r', 'shopify_liquid_test_helper',
                                         'example_spec.rb', chdir: dir)
        expect(status).to be_success, output
      end
    end
  end
end
