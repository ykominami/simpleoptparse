# frozen_string_literal: true

RSpec.describe Simpleoptparse do
  it 'has a version number' do
    expect(Simpleoptparse::VERSION).not_to be_nil
  end

  describe Simpleoptparse::Simpleoptparse do
    describe '.parse' do
      def parse(argv, &block)
        described_class.parse(argv, {}, 'Usage: demo [options]', '1.2.3', 'stable', &block)
      end

      it 'returns positional arguments when no block is given' do
        expect(parse(%w[first second])).to eq(%w[first second])
      end

      it 'yields the parser with the supplied banner, version and release' do
        metadata = { banner: 'Usage: demo [options]', version: '1.2.3', release: 'stable' }
        expect { |block| parse([], &block) }.to yield_with_args(an_object_having_attributes(metadata))
      end

      it 'passes converted option values to the registered handler' do
        count = nil
        parse(%w[--count 3]) { |parser| parser.on('--count N', Integer) { |n| count = n } }
        expect(count).to eq(3)
      end

      it 'removes options in place and keeps arguments after the separator' do
        argv = %w[-v -- -v file]
        parse(argv) { |parser| parser.on('-v') }
        expect(argv).to eq(%w[-v file])
      end

      it 'reports the unknown option and usage before exiting with status 20', :aggregate_failures do
        expect { parse(%w[--unknown]) }
          .to output(/--unknown.*Usage: demo \[options\]/m).to_stdout
          .and raise_error(SystemExit) { |error| expect(error.status).to eq(20) }
      end

      it 'propagates missing arguments for known options' do
        expect { parse(%w[--count]) { |parser| parser.on('--count N', Integer) } }
          .to raise_error(OptionParser::MissingArgument)
      end
    end
  end
end
