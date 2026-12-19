module Z3
  class ComplexExpr < ArithExpr
    # The Real-valued components of this Complex expression.
    def real
      RealSort.new.new(LowLevel.mk_real_part(self))
    end
    alias real_part real

    def imag
      RealSort.new.new(LowLevel.mk_imag_part(self))
    end
    alias imaginary imag
    alias imag_part imag

    # Z3's Complex theory deliberately has no ordering, absolute value, or power.
    def >(other)
      raise Z3::Exception, "Can't compare Complex values"
    end

    def >=(other)
      raise Z3::Exception, "Can't compare Complex values"
    end

    def <=(other)
      raise Z3::Exception, "Can't compare Complex values"
    end

    def <(other)
      raise Z3::Exception, "Can't compare Complex values"
    end

    def **(other)
      raise Z3::Exception, "Can't exponentiate Complex values"
    end

    def abs
      raise Z3::Exception, "Can't take the absolute value of a Complex value"
    end

    public_class_method :new
  end
end
