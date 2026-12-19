module Z3
  # Z3 5.5's Complex numbers are pairs of Reals. They support arithmetic and
  # equality, but not ordering or exponentiation.
  class ComplexSort < Sort
    def initialize
      unless Z3.version_at_least?(5, 5)
        raise Z3::Exception, "Complex numbers need Z3 5.5 or newer"
      end
      super LowLevel.mk_complex_sort
    end

    def expr_class
      ComplexExpr
    end

    def from_const(value)
      real = RealSort.new
      if value.is_a?(::Complex)
        new LowLevel.mk_complex(real.cast(value.real), real.cast(value.imag))
      else
        new LowLevel.mk_complex(real.cast(value), real.from_const(0))
      end
    end

    def from_value(value)
      return value if value.is_a?(ComplexExpr)
      if value.is_a?(IntExpr) or value.is_a?(RealExpr)
        real = RealSort.new
        return new LowLevel.mk_complex(real.cast(value), real.from_const(0))
      end
      raise cant_convert(value)
    end

    # Complex is wider than Int and Real, so their values are embedded when they
    # meet a Complex value in an arithmetic expression.
    def >(other)
      raise ArgumentError unless other.is_a?(Sort)
      other.is_a?(IntSort) or other.is_a?(RealSort)
    end

    public_class_method :new
  end
end
