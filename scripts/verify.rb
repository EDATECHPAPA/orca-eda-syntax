require 'json'
manifest = JSON.parse(File.read('orca-plugin.json'))
raise 'wrong execution profile' unless manifest['manifestVersion'] == 2 && manifest['execution'] == 'data' && manifest['capabilities'] == []
expected = %w[.sdc .xdc .upf .cpf .tcl .do .f .sp .cir .scs .cdl]
syntaxes = manifest.fetch('contributes').fetch('syntaxes')
raise 'extension coverage mismatch' unless syntaxes.flat_map { |s| s.fetch('extensions') }.sort == expected.sort
syntaxes.each do |syntax|
  grammar = JSON.parse(File.read(syntax.fetch('path')))
  JSON.parse(File.read(syntax.fetch('configuration')))
  raise 'scope mismatch' unless grammar.fetch('scopeName') == syntax.fetch('scopeName')
  walk = lambda do |node|
    case node
    when Hash
      node.each { |key, value| Regexp.new(value) if %w[match begin end while].include?(key) && value.is_a?(String); walk.call(value) }
    when Array then node.each { |value| walk.call(value) }
    end
  end
  walk.call(grammar)
end
checks = {
  'tests/fixtures/timing.sdc' => ['eda-tcl', 'keyword.control.eda-tcl', 'create_clock'],
  'tests/fixtures/power.upf' => ['eda-tcl', 'keyword.control.eda-tcl', 'create_power_domain'],
  'tests/fixtures/inverter.sp' => ['eda-spice', 'keyword.control.directive.spice', '.subckt'],
  'tests/fixtures/inverter.scs' => ['eda-spectre', 'keyword.control.spectre', 'subckt']
}
checks.each do |file, (id, scope, token)|
  syntax = syntaxes.find { |s| s['id'] == id }
  grammar = JSON.parse(File.read(syntax.fetch('path')))
  pattern = grammar.fetch('patterns').find { |p| p['name'] == scope }.fetch('match')
  raise "#{file}: missing token #{token}" unless File.readlines(file).any? { |line| (m = Regexp.new(pattern).match(line)) && m[0].include?(token) }
end
puts 'JSON, grammar regexes, extension coverage, and fixture checks passed.'
