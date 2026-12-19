module Z3
  class RCF
    attr_reader :_rcf_num

    def initialize(_rcf_num)
      @_rcf_num = _rcf_num
      ObjectSpace.define_finalizer(self, RCF.finalizer(_rcf_num))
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

    def inverse
      RCF.new(Z3::LowLevel.rcf_inv(self))
    end

    def **(exponent)
      raise Z3::Exception, "Nonnegative Integer required" unless exponent.is_a?(Integer) and exponent >= 0
      RCF.new(Z3::LowLevel.rcf_power(self, exponent))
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

    def coefficients
      raise Z3::Exception, "RCF algebraic number required" unless algebraic?
      Z3::LowLevel.rcf_num_coefficients(self).times.map do |index|
        RCF.new(Z3::LowLevel.rcf_coefficient(self, index))
      end
    end

    def sign_conditions
      raise Z3::Exception, "RCF algebraic number required" unless algebraic?
      Z3::LowLevel.rcf_num_sign_conditions(self).times.map do |index|
        {
          coefficients: Z3::LowLevel.rcf_num_sign_condition_coefficients(self, index).times.map do |coefficient_index|
            RCF.new(Z3::LowLevel.rcf_sign_condition_coefficient(self, index, coefficient_index))
          end,
          sign: Z3::LowLevel.rcf_sign_condition_sign(self, index),
        }
      end
    end

    def interval
      raise Z3::Exception, "RCF algebraic number required" unless algebraic?
      interval = Z3::LowLevel.rcf_interval(self)
      return nil unless interval
      {
        lower: interval[:lower_is_inf] ? nil : RCF.new(interval[:lower]),
        lower_open: interval[:lower_is_open],
        upper: interval[:upper_is_inf] ? nil : RCF.new(interval[:upper]),
        upper_open: interval[:upper_is_open],
      }
    end

    def extension_index
      index = Z3::LowLevel.rcf_extension_index(self)
      return nil if index == (1 << (FFI.type_size(:uint) * 8)) - 1
      index
    end

    def infinitesimal?
      Z3::LowLevel.rcf_is_infinitesimal(self)
    end

    def infinitesimal_name
      raise Z3::Exception, "RCF infinitesimal required" unless infinitesimal?
      Z3::LowLevel.symbol_value(Z3::LowLevel.rcf_infinitesimal_name(self))
    end

    def rational?
      Z3::LowLevel.rcf_is_rational(self)
    end

    def transcendental?
      Z3::LowLevel.rcf_is_transcendental(self)
    end

    def transcendental_name
      raise Z3::Exception, "RCF transcendental required" unless transcendental?
      Z3::LowLevel.symbol_value(Z3::LowLevel.rcf_transcendental_name(self))
    end

    def coerce(other)
      [RCF.coerce(other), self]
    end

    def to_decimal(digits)
      Z3::LowLevel.rcf_num_to_decimal_string(self, digits)
    end

    def to_s(compact: true, html: false)
      Z3::LowLevel.rcf_num_to_string(self, compact, html)
    end

    def inspect
      "RCF<#{to_s}>"
    end

    def numerator_denominator
      Z3::LowLevel.rcf_get_numerator_denominator(self).map { |number| RCF.new(number) }
    end

    class << self
      # Must not close over the wrapper, or it would keep the RCF numeral alive forever.
      def finalizer(_rcf_num)
        proc { Z3::LowLevel.rcf_del_pointer(_rcf_num) }
      end

      def coerce(number)
        case number
        when RCF
          number
        when Integer, Rational
          RCF.new(Z3::LowLevel::rcf_mk_rational(number.to_s))
        when Float
          raise Z3::Exception, "Can't convert non-finite Float into RCF" unless number.finite?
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

      def infinitesimal
        RCF.new(Z3::LowLevel.rcf_mk_infinitesimal)
      end

      # Coefficients are in ascending order: roots(a0, a1, ..., an) finds the
      # real roots of a0 + a1*x + ... + an*x**n.
      def roots(*coefficients)
        raise Z3::Exception, "At least one coefficient required" if coefficients.empty?
        coefficients = coefficients.map { |coefficient| coerce(coefficient) }
        raise Z3::Exception, "Zero polynomial has no roots" if coefficients.all? { |coefficient| coefficient == 0 }
        Z3::LowLevel.rcf_mk_roots(coefficients).map { |root| RCF.new(root) }
      end
    end
  end
end
