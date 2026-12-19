module Z3
  describe ComplexExpr do
    before { skip "Complex numbers were added in Z3 5.5" unless Z3.version_at_least?(5, 5) }

    let(:sort) { ComplexSort.new }
    let(:z) { Z3.Complex("z") }

    it "constructs Ruby Complex constants and coerces them into arithmetic" do
      value = Complex(Rational(1, 2), -3)
      expect(sort.from_const(value)).to stringify("Complex(1/2, -3)")
      expect(Z3.Const(value).sort).to eq(sort)
      expect(z + value).to stringify("z + Complex(1/2, -3)")
      expect(value + z).to stringify("Complex(1/2, -3) + z")
    end

    it "embeds Int and Real values into Complex arithmetic" do
      real = Z3.Real("r")
      expect(z + 2).to stringify("z + Complex(2, 0)")
      expect(real + z).to stringify("Complex(r, 0) + z")
      expect([z == Complex(2, -3)]).to have_solution(z => sort.from_const(Complex(2, -3)))
    end

    it "exposes real and imaginary parts" do
      value = sort.from_const(Complex(Rational(1, 2), -3))
      expect(value.real).to stringify("Complex(1/2, -3).real")
      expect(value.imag).to stringify("Complex(1/2, -3).imag")
      expect(value.imaginary).to be_same_as(value.imag)
      expect(value.real_part).to be_same_as(value.real)
      expect(value.imag_part).to be_same_as(value.imag)
    end

    it "supports arithmetic and rejects unsupported arithmetic operations" do
      expect((z * Complex(2, -1)).sort).to eq(sort)
      expect { z > 0 }.to raise_error(Z3::Exception, /compare Complex/)
      expect { z ** 2 }.to raise_error(Z3::Exception, /exponentiate Complex/)
      expect { ArithExpr.Power(z, 2) }.to raise_error(Z3::Exception, /exponentiate Complex/)
      expect { z.abs }.to raise_error(Z3::Exception, /absolute value.*Complex/)
    end
  end
end
