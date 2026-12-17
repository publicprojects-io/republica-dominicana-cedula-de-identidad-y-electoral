# frozen_string_literal: true

require_relative "republica_dominicana_cedula_de_identidad_y_electoral/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Identity and Electoral Card of Dominican Republic (Cédula de Identidad y
  # Electoral).
  #
  # Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a
  # seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits.
  # A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning,
  # not a rejection.
  #
  # Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check
  # is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
  # `validate` checks only the characters and the length; call `luhn_check_passes` to apply the
  # check as a warning.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:length+: too few or too many characters once separators are removed.
  #
  # Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  # that passes is well formed; it does not prove that the identifier was issued.
  #
  # Input is read as UTF-8. A String in another encoding is converted first, and bytes that are
  # not valid in their encoding never raise: they are read as U+FFFD, which no scheme accepts.
  #
  # @example
  #   require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"
  #
  #   PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("001-1391820-5") # => nil
  #   number = PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Identifier.parse("001-1391820-5")
  #   number.value # => "00113918205"
  #
  # This gem is the Ruby twin of the Rust crate
  # republica-dominicana-cedula-de-identidad-y-electoral: same rules, same error kinds, same worked
  # examples. The contract is in spec/index.md.
  module RepublicaDominicanaCedulaDeIdentidadYElectoral
    # The error kinds, in the order of the Rust crate's +Error+ variants. They are the same in
    # every gem of this family; a kind carries no part of the rejected input, so it is safe to
    # log.
    #
    # - +:characters+: Characters that cannot appear in this identifier. For this identifier: a
    #   character outside the identifier's alphabet, such as a letter where only digits belong, a
    #   lower-case letter, or a symbol.
    # - +:length+: The wrong number of characters. For this identifier: too few or too many
    #   characters once separators are removed.
    # - +:checksum+: The check digit or check letter does not match. Never reported by this
    #   identifier; it exists so that every identifier package has the same error kinds.
    # - +:date+: An embedded date of birth that is not a real calendar date. Never reported by
    #   this identifier; it exists so that every identifier package has the same error kinds.
    # - +:structure+: Another structural rule of the scheme (an unassigned prefix, a reserved
    #   block, an impossible serial). Never reported by this identifier; it exists so that every
    #   identifier package has the same error kinds.
    KINDS = %i[characters length checksum date structure].freeze

    # A short lower-case description of each error kind, the same text as the Rust crate's
    # +Display+. It never contains any part of the input.
    DESCRIPTIONS = {
      characters: "characters that cannot appear in this identifier",
      length: "the wrong number of characters",
      checksum: "the check digit or check letter does not match",
      date: "an embedded date that is not a real calendar date",
      structure: "a structural rule of the scheme is broken"
    }.freeze
    private_constant :DESCRIPTIONS

    # Raised by Identifier.parse for a value that
    # RepublicaDominicanaCedulaDeIdentidadYElectoral.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {RepublicaDominicanaCedulaDeIdentidadYElectoral.describe}); neither contains any part of the
    # input, so it is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(RepublicaDominicanaCedulaDeIdentidadYElectoral.describe(kind))
      end
    end

    # A Identity and Electoral Card (Dominican Republic) that has passed
    # RepublicaDominicanaCedulaDeIdentidadYElectoral.validate, held in its compact form.
    #
    # Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The
    # check is a Luhn check over all eleven digits, but a few early numbers fail it and are still
    # valid, so `validate` checks only the characters and the length; call `luhn_check_passes` to
    # apply the check as a warning.
    #
    # Constructing one validates first (+new+ and {.parse} raise {Error}; {.try_parse} returns
    # nil), so holding one proves the value is well formed. Instances are frozen. Equality,
    # hashing and ordering use the compact form, so two spellings of the same identifier are
    # equal.
    class Identifier
      include Comparable

      # @return [String] the identifier in its compact form.
      attr_reader :value

      # Validate the identifier and keep its compact form.
      #
      # @param value [String]
      # @return [Identifier]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def self.parse(value)
        new(value)
      end

      # Like {.parse}, but return nil instead of raising for an invalid value.
      #
      # @param value [String]
      # @return [Identifier, nil]
      # @raise [TypeError] if +value+ is not a String.
      def self.try_parse(value)
        RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value)
        raise Error, kind if kind

        @value = RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(value).freeze
        freeze
      end

      # @return [String] the compact form, without separators.
      def to_s
        @value
      end

      # @return [String]
      def inspect
        "#<#{self.class.name} #{@value.inspect}>"
      end

      # Orders by the compact form.
      #
      # @param other [Object]
      # @return [Integer, nil] nil when +other+ is not an Identifier.
      def <=>(other)
        other.is_a?(Identifier) ? @value <=> other.value : nil
      end

      # True when both hold the same compact form.
      #
      # @param other [Object]
      # @return [Boolean]
      def ==(other)
        other.is_a?(Identifier) && @value == other.value
      end
      alias eql? ==

      # @return [Integer] a hash of the compact form.
      def hash
        [Identifier, @value].hash
      end
    end

    class << self
      # Validate a Identity and Electoral Card (Dominican Republic). The value is first reduced to
      # its compact form; the rules then run in order and the first one broken is returned.
      #
      # A passing value is well formed; it is not proof that the identifier was issued.
      #
      # @param value [String]
      # @return [Symbol, nil] nil when every rule passes, otherwise the first rule broken, one of
      #   {KINDS}.
      # @raise [TypeError] if +value+ is not a String.
      def validate(value)
        # Separators are removed first, then the identifier's own rules run on what remains.
        validate_compact(compact_unchecked(utf8(value)))
      end

      # True when {.validate} accepts the identifier.
      #
      # @param value [String]
      # @return [Boolean]
      # @raise [TypeError] if +value+ is not a String.
      def valid?(value)
        validate(value).nil?
      end

      # The identifier with its separators (space, dot, dash, slash) removed; nothing else is
      # touched.
      #
      # .validate calls this first, and Identifier stores its result. It never fails on a String:
      # validation, not normalization, decides whether a value is acceptable. Applying it twice
      # gives the same result as applying it once. The result is a UTF-8 String.
      #
      # @param value [String]
      # @return [String]
      # @raise [TypeError] if +value+ is not a String.
      def compact(value)
        compact_unchecked(utf8(value)).dup
      end

      # A short lower-case description of an error kind, the same text as the Rust crate's
      # +Display+. It never contains any part of the input.
      #
      # @param kind [Symbol] one of {KINDS}.
      # @return [String]
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def describe(kind)
        DESCRIPTIONS.fetch(kind) { raise ArgumentError, "unknown error kind" }
      end

      private

      # The value as a valid UTF-8 String. A String in another encoding is converted; bytes that
      # are not valid in their encoding become U+FFFD. Raises TypeError, without echoing the
      # value, for anything that is not a String.
      #
      # @param value [String]
      # @return [String]
      def utf8(value)
        raise TypeError, "expected String, got #{value.class}" unless value.is_a?(String)

        s =
          if value.encoding == Encoding::UTF_8
            value
          elsif value.encoding == Encoding::BINARY || value.encoding == Encoding::US_ASCII
            value.dup.force_encoding(Encoding::UTF_8)
          else
            begin
              value.encode(Encoding::UTF_8, invalid: :replace, undef: :replace)
            rescue EncodingError
              value.dup.force_encoding(Encoding::UTF_8)
            end
          end
        s.valid_encoding? ? s : s.scrub
      end

      # -----------------------------------------------------------------------------------------
      # The validator. It receives the compact form and applies the scheme's rules in order,
      # returning the first rule broken, or nil when every rule passes. It returns exactly what
      # the Rust crate's validator returns for the same input.

      def validate_compact(s)
        # Format only: eleven digits. The Luhn check is not enforced here because some valid early
        # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
        check_digits(s, 11)
      end

      # True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
      # not a rejection: a few early numbers fail it and are still valid.
      #
      # @example
      #   PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral
      #     .luhn_check_passes("001-1391820-5") # => true
      #
      # @param value [String]
      # @return [Boolean]
      # @raise [TypeError] if +value+ is not a String.
      def luhn_check_passes(value)
        # Strip the dashes, then run the standard Luhn check over all eleven digits.
        luhn_valid(compact(value))
      end

      # Separators removed; see compact.
      #
      # @param value [String]
      # @return [String]
      def compact_unchecked(value)
        strip_separators(value)
      end

    public :luhn_check_passes

      # -----------------------------------------------------------------------------------------
      # Private helpers. Each identifier gem carries its own copy of the helpers it uses, so the
      # gems share no code and have no dependencies.

      # The identifier with its separators (space, dot, dash, slash) removed; nothing else is
      # touched.
      #
      # @param value [String]
      # @return [String]
      def strip_separators(value)
        value.delete(" ./-")
      end

      # True when +s+ is non-empty and every character is an ASCII digit.
      #
      # @param s [String]
      # @return [Boolean]
      def is_digits(s)
        s.match?(/\A[0-9]+\z/)
      end

      # Every character a digit (else +:characters+), and one of the allowed lengths (else
      # +:length+); nil when both hold.
      #
      # @param s [String]
      # @param lengths [Array<Integer>]
      # @return [Symbol, nil]
      def check_digits(s, *lengths)
        return :characters unless is_digits(s)
        return :length unless lengths.include?(s.length)

        nil
      end

      # True when +digits+ (check digit last) passes the Luhn check (ISO/IEC 7812-1).
      #
      # @param digits [String]
      # @return [Boolean]
      def luhn_valid(digits)
        return false unless is_digits(digits)

        total = 0
        digits.reverse.each_char.with_index do |c, i|
          d = c.ord - 48
          if i.odd?
            d *= 2
            d -= 9 if d > 9
          end
          total += d
        end
        (total % 10).zero?
      end
    end
  end
end
