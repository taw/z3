module Z3
  class RCF
    attr_reader :_rcf_num

    def initialize(_rcf_num)
      @_rcf_num = _rcf_num
    end

    def +(other)
      RCF.new(Z3::LowLevel.rcf_add(self, RCF.coerce(other)))
    end

    def -(other)
      RCF.new(Z3::LowLevel.rcf_sub(self, RCF.coerce(other)))
    end

    def *(other)
      RCF.new(Z3::LowLevel.rcf_mul(self, RCF.coerce(other)))
    end

    def /(other)
      RCF.new(Z3::LowLevel.rcf_div(self, RCF.coerce(other)))
    end

    def -@
      RCF.new(Z3::LowLevel.rcf_neg(self))
    end

    def ==(other)
      Z3::LowLevel.rcf_eq(self, RCF.coerce(other))
    end

    def !=(other)
      Z3::LowLevel.rcf_neq(self, RCF.coerce(other))
    end

    def >(other)
      Z3::LowLevel.rcf_gt(self, RCF.coerce(other))
    end

    def >=(other)
      Z3::LowLevel.rcf_ge(self, RCF.coerce(other))
    end

    def <(other)
      Z3::LowLevel.rcf_lt(self, RCF.coerce(other))
    end

    def <=(other)
      Z3::LowLevel.rcf_le(self, RCF.coerce(other))
    end

    def algebraic?
      Z3::LowLevel.rcf_is_algebraic(self)
    end

    def infinitesimal?
      Z3::LowLevel.rcf_is_infinitesimal(self)
    end

    def rational?
      Z3::LowLevel.rcf_is_rational(self)
    end

    def transcendental?
      Z3::LowLevel.rcf_is_transcendental(self)
    end

    def coerce(other)
      [RCF.coerce(other), self]
    end

    def to_decimal(digits)
      Z3::LowLevel.rcf_num_to_decimal_string(self, digits)
    end

    class << self
      def coerce(number)
        case number
        when RCF
          number
        when Integer, Rational
          RCF.new(Z3::LowLevel::rcf_mk_rational(number.to_s))
        else
          raise Z3::Exception, "Can't convert expression #{number} into RCF"
        end
      end

      def E
        RCF.new(Z3::LowLevel.rcf_mk_e)
      end

      def PI
        RCF.new(Z3::LowLevel.rcf_mk_pi)
      end
    end
  end
end
