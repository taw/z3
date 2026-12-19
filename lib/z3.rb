# SetExpr#value gives a Ruby Set, and Ruby only autoloads that from 3.1
require "set"

module Z3
end

# Low level base classes, do not use directly
require_relative "z3/very_low_level"
require_relative "z3/very_low_level_auto"
require_relative "z3/low_level"
require_relative "z3/low_level_auto"

# Classes
require_relative "z3/reference_counted"
require_relative "z3/ast"
require_relative "z3/context"
require_relative "z3/param_descrs"
require_relative "z3/params"
require_relative "z3/solver"
require_relative "z3/optimize"
require_relative "z3/model"
require_relative "z3/exception"
require_relative "z3/func_decl"
require_relative "z3/seq_function"
require_relative "z3/rcf"

# Sorts
require_relative "z3/sort/sort"
require_relative "z3/sort/int_sort"
require_relative "z3/sort/real_sort"
require_relative "z3/sort/complex_sort"
require_relative "z3/sort/bool_sort"
require_relative "z3/sort/bitvec_sort"
require_relative "z3/sort/float_sort"
require_relative "z3/sort/rounding_mode_sort"
require_relative "z3/sort/set_sort"
require_relative "z3/sort/finite_set_sort"
require_relative "z3/sort/array_sort"
require_relative "z3/sort/uninterpreted_sort"
require_relative "z3/sort/finite_domain_sort"
require_relative "z3/sort/enum_sort"
require_relative "z3/sort/tuple_sort"
require_relative "z3/sort/datatype_sort"
require_relative "z3/sort/char_sort"
require_relative "z3/sort/seq_sort"
require_relative "z3/sort/string_sort"
require_relative "z3/sort/re_sort"
require_relative "z3/sort/type_variable_sort"

# ASTs
require_relative "z3/expr/expr"
require_relative "z3/expr/array_value"
require_relative "z3/expr/arith_expr"
require_relative "z3/expr/int_expr"
require_relative "z3/expr/real_expr"
require_relative "z3/expr/complex_expr"
require_relative "z3/expr/bool_expr"
require_relative "z3/expr/bitvec_expr"
require_relative "z3/expr/float_expr"
require_relative "z3/expr/rounding_mode_expr"
require_relative "z3/expr/set_expr"
require_relative "z3/expr/finite_set_expr"
require_relative "z3/expr/array_expr"
require_relative "z3/expr/uninterpreted_expr"
require_relative "z3/expr/datatype_expr"
require_relative "z3/expr/finite_domain_expr"
require_relative "z3/expr/enum_expr"
require_relative "z3/expr/tuple_expr"
require_relative "z3/expr/seq_map_fold"
require_relative "z3/expr/char_expr"
require_relative "z3/expr/seq_expr"
require_relative "z3/expr/string_expr"
require_relative "z3/expr/re_expr"
require_relative "z3/expr/type_variable_expr"

# Tactics, Probes, and Goals
require_relative "z3/tactic"
require_relative "z3/probe"
require_relative "z3/goal"
require_relative "z3/apply_result"
require_relative "z3/simplifier"

# Python-style interface
require_relative "z3/interface"

# Printer
require_relative "z3/printer"

# Hacks
require_relative "z3/hacks"
