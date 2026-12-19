module Z3
  class ArithExpr < Expr
    def +(other)
      Expr.Add(self, other)
    end

    def -(other)
      Expr.Sub(self, other)
    end

    def *(other)
      Expr.Mul(self, other)
    end

    def /(other)
      ArithExpr.Div(self, other)
    end

    def **(other)
      ArithExpr.Power(self, other)
    end

    def >(other)
      Expr.Gt(self, other)
    end

    def >=(other)
      Expr.Ge(self, other)
    end

    def <=(other)
      Expr.Le(self, other)
    end

    def <(other)
      Expr.Lt(self, other)
    end

    def -@
      sort.new(LowLevel.mk_unary_minus(self))
    end

    def zero?
      self == 0
    end

    def nonzero?
      self != 0
    end

    def positive?
      self > 0
    end

    def negative?
      self < 0
    end

    def abs
      sort.new(LowLevel.mk_abs(self))
    end

    class << self
      def coerce_to_same_arith_sort(*args)
        args = coerce_to_same_sort(*args)
        unless args[0].is_a?(IntExpr) or args[0].is_a?(RealExpr) or args[0].is_a?(ComplexExpr)
          raise Z3::Exception, "Int, Real, or Complex value expected"
        end
        args
      end

      def Div(a,b)
        a, b = coerce_to_same_arith_sort(a, b)
        a.sort.new(LowLevel.mk_div(a, b))
      end

      def Power(a, b)
        # Wait, is this even legitimate that it's I**I and R**R?
        a, b = coerce_to_same_arith_sort(a, b)
        raise Z3::Exception, "Can't exponentiate Complex values" if a.is_a?(ComplexExpr)
        a.sort.new(LowLevel.mk_power(a, b))
      end
    end
  end
end
