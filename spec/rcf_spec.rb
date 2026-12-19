require "weakref"

module Z3
  describe RCF do
    def expect_rcf_to_equal(actual, expected)
      expect(LowLevel.rcf_eq(actual, RCF.coerce(expected))).to be true
    end

    let(:two) { RCF.coerce(2) }
    let(:three) { RCF.coerce(3) }
    let(:root_two) { RCF.roots(-2, 0, 1).last }

    describe ".coerce" do
      it "accepts finite Float values as decimal rationals" do
        expect_rcf_to_equal(RCF.coerce(0.1), Rational(1, 10))
        expect_rcf_to_equal(RCF.coerce(2.5), Rational(5, 2))
        expect_rcf_to_equal(RCF.coerce(1.0e-20), Rational(1, 10**20))
      end

      it "rejects non-finite Float values" do
        expect { RCF.coerce(Float::NAN) }.to raise_error(Z3::Exception, "Can't convert non-finite Float into RCF")
        expect { RCF.coerce(Float::INFINITY) }.to raise_error(Z3::Exception, "Can't convert non-finite Float into RCF")
        expect { RCF.coerce(-Float::INFINITY) }.to raise_error(Z3::Exception, "Can't convert non-finite Float into RCF")
      end
    end

    it "releases its native numeral when collected" do
      released = []
      pointer = FFI::Pointer.new(0x1234)
      allow(LowLevel).to receive(:rcf_del_pointer) { |actual| released << actual }
      reference = nil
      Thread.new { reference = WeakRef.new(RCF.new(pointer)) }.join

      5.times { GC.start(full_mark: true, immediate_sweep: true) }

      expect(reference.weakref_alive?).to be_falsey
      expect(released).to include(pointer)
    end

    it "+" do
      expect_rcf_to_equal(two + three, 5)
      expect_rcf_to_equal(two + Rational(1, 3), Rational(7, 3))
      expect_rcf_to_equal(2 + three, 5)
    end

    it "-" do
      expect_rcf_to_equal(two - three, -1)
      expect_rcf_to_equal(two - Rational(1, 3), Rational(5, 3))
      expect_rcf_to_equal(2 - three, -1)
    end

    it "*" do
      expect_rcf_to_equal(two * three, 6)
      expect_rcf_to_equal(two * Rational(1, 3), Rational(2, 3))
      expect_rcf_to_equal(2 * three, 6)
    end

    it "/" do
      expect_rcf_to_equal(two / three, Rational(2, 3))
      expect_rcf_to_equal(two / Rational(1, 3), 6)
      expect_rcf_to_equal(2 / three, Rational(2, 3))
    end

    it "#inverse" do
      expect_rcf_to_equal(two.inverse, Rational(1, 2))
      expect_rcf_to_equal(RCF.coerce(Rational(2, 3)).inverse, Rational(3, 2))
    end

    it "**" do
      expect_rcf_to_equal(two ** 0, 1)
      expect_rcf_to_equal(two ** 3, 8)
      expect { two ** -1 }.to raise_error(Z3::Exception, "Nonnegative Integer required")
      expect { two ** Rational(1, 2) }.to raise_error(Z3::Exception, "Nonnegative Integer required")
      expect { two ** three }.to raise_error(Z3::Exception, "Nonnegative Integer required")
    end

    it "#numerator_denominator" do
      expect(RCF.coerce(Rational(2, 3)).numerator_denominator).to eq([RCF.coerce(2), RCF.coerce(3)])
      expect(RCF.coerce(Rational(-2, 3)).numerator_denominator).to eq([RCF.coerce(-2), RCF.coerce(3)])
      expect(two.numerator_denominator).to eq([RCF.coerce(2), RCF.coerce(1)])
    end

    it "#to_s" do
      expect(RCF.PI.to_s).to eq("pi")
      expect(RCF.PI.to_s(html: true)).to eq("&pi;")
      expect(root_two.to_s).to_not eq(root_two.to_s(compact: false))
    end

    it "#inspect" do
      expect(RCF.coerce(Rational(1, 3)).inspect).to eq("RCF<1/3>")
      expect(RCF.PI.inspect).to eq("RCF<pi>")
      expect(root_two.inspect).to eq("RCF<#{root_two}>")
    end

    it "unary -" do
      expect_rcf_to_equal(-two, -2)
      expect_rcf_to_equal(-RCF.coerce(0), 0)
    end

    it "==" do
      expect(two == 2).to be true
      expect(two == Rational(2, 1)).to be true
      expect(two == three).to be false
    end

    it "!=" do
      expect(two != 2).to be false
      expect(two != three).to be true
    end

    it ">" do
      expect(three > 2).to be true
      expect(two > 2).to be false
      expect(two > three).to be false
      expect(2 > three).to be false
    end

    it ">=" do
      expect(three >= 2).to be true
      expect(two >= 2).to be true
      expect(two >= three).to be false
      expect(2 >= three).to be false
    end

    it "<" do
      expect(three < 2).to be false
      expect(two < 2).to be false
      expect(two < three).to be true
      expect(2 < three).to be true
    end

    it "<=" do
      expect(three <= 2).to be false
      expect(two <= 2).to be true
      expect(two <= three).to be true
      expect(2 <= three).to be true
    end

    it "algebraic?" do
      expect(root_two.algebraic?).to be true
      expect(two.algebraic?).to be false
      expect(RCF.E.algebraic?).to be false
    end

    it "#coefficients" do
      expect(root_two.coefficients).to eq([RCF.coerce(-2), RCF.coerce(0), RCF.coerce(1)])
      expect { two.coefficients }.to raise_error(Z3::Exception, "RCF algebraic number required")
    end

    it "#sign_conditions" do
      infinitesimal = RCF.infinitesimal
      conditions = RCF.roots(RCF.E, RCF.PI, infinitesimal).flat_map(&:sign_conditions)

      expect(conditions.map { |condition| condition[:coefficients].first }).to all(eq(RCF.PI))
      condition_infinitesimals = conditions.map { |condition| condition[:coefficients].last }
      expect(condition_infinitesimals).to all(be_infinitesimal)
      expect(condition_infinitesimals.map(&:infinitesimal_name)).to all(eq(infinitesimal.infinitesimal_name))
      expect(condition_infinitesimals).to all(satisfy { |condition_infinitesimal| condition_infinitesimal != infinitesimal })
      expect(conditions.map { |condition| condition[:sign] }).to contain_exactly(-1, 1)
      expect { two.sign_conditions }.to raise_error(Z3::Exception, "RCF algebraic number required")
    end

    it "#interval" do
      interval = root_two.interval

      expect(interval).to include(:lower, :lower_open, :upper, :upper_open)
      expect(interval[:lower_open]).to satisfy { |open| open == true or open == false }
      expect(interval[:upper_open]).to satisfy { |open| open == true or open == false }
      expect(interval[:lower]).to be <= root_two if interval[:lower]
      expect(interval[:upper]).to be >= root_two if interval[:upper]
      expect { two.interval }.to raise_error(Z3::Exception, "RCF algebraic number required")
    end

    it "#extension_index" do
      expect(RCF.E.extension_index).to be_a(Integer)
      expect(RCF.PI.extension_index).to be_a(Integer)
      expect(RCF.E.extension_index).to_not eq(RCF.PI.extension_index)
      expect(two.extension_index).to be nil
    end

    it "infinitesimal?" do
      expect(two.infinitesimal?).to be false
      expect(root_two.infinitesimal?).to be false
      expect(RCF.E.infinitesimal?).to be false
    end

    describe ".infinitesimal" do
      it "creates a new, successively smaller infinitesimal" do
        first = RCF.infinitesimal
        second = RCF.infinitesimal
        third = RCF.infinitesimal

        expect([first, second, third]).to all(be_infinitesimal)
        expect(first).to be > second
        expect(second).to be > third
        expect(third).to be > 0
      end

      it "reuses an infinitesimal's name for values derived from it" do
        infinitesimal = RCF.infinitesimal
        twice = infinitesimal * 2

        expect(twice.infinitesimal_name).to eq(infinitesimal.infinitesimal_name)
        expect(twice).to_not eq(infinitesimal)
      end
    end

    it "#infinitesimal_name rejects non-infinitesimals" do
      expect { two.infinitesimal_name }.to raise_error(Z3::Exception, "RCF infinitesimal required")
    end

    it "rational?" do
      expect(two.rational?).to be true
      expect(RCF.coerce(Rational(1, 3)).rational?).to be true
      expect(root_two.rational?).to be false
      expect(RCF.E.rational?).to be false
    end

    it "transcendental?" do
      expect(RCF.E.transcendental?).to be true
      expect(RCF.PI.transcendental?).to be true
      expect(two.transcendental?).to be false
      expect(root_two.transcendental?).to be false
    end

    it "#transcendental_name" do
      expect(RCF.E.transcendental_name).to eq("e")
      expect(RCF.PI.transcendental_name).to eq("pi")
      expect { two.transcendental_name }.to raise_error(Z3::Exception, "RCF transcendental required")
    end

    describe ".roots" do
      it "returns the real roots of a polynomial with coefficients in ascending order" do
        roots = RCF.roots(-2, 0, 1)

        expect(roots).to all(be_a(RCF))
        expect(roots.size).to eq(2)
        expect(roots).to all(be_algebraic)
        expect(roots).to all(satisfy { |root| root ** 2 == 2 })
        expect(roots.first).to be < roots.last
      end

      it "returns no roots for a non-zero constant polynomial" do
        expect(RCF.roots(1)).to eq([])
      end

      it "rejects an empty or zero polynomial" do
        expect { RCF.roots }.to raise_error(Z3::Exception, "At least one coefficient required")
        expect { RCF.roots(0, 0) }.to raise_error(Z3::Exception, "Zero polynomial has no roots")
      end
    end
  end
end
