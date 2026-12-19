module Z3
  describe RCF do
    def expect_rcf_to_equal(actual, expected)
      expect(LowLevel.rcf_eq(actual, RCF.coerce(expected))).to be true
    end

    let(:two) { RCF.coerce(2) }
    let(:three) { RCF.coerce(3) }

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
      expect(two.algebraic?).to be false
      expect(RCF.E.algebraic?).to be false
    end

    it "infinitesimal?" do
      expect(two.infinitesimal?).to be false
      expect(RCF.E.infinitesimal?).to be false
    end

    it "rational?" do
      expect(two.rational?).to be true
      expect(RCF.coerce(Rational(1, 3)).rational?).to be true
      expect(RCF.E.rational?).to be false
    end

    it "transcendental?" do
      expect(RCF.E.transcendental?).to be true
      expect(RCF.PI.transcendental?).to be true
      expect(two.transcendental?).to be false
    end
  end
end
