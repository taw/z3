# Seriously do not use this directly in your code
require "ffi"

module Z3
  module VeryLowLevel
    extend FFI::Library
    ffi_lib ["libz3.so.4.8", "libz3.so", "z3", "libz3"]

    class << self
      # Aliases defined just to make APIs below look nicer
      def attach_function(name, arg_types, return_type)
        arg_types = arg_types.map { |t| map_type(t) }
        return_type = map_type(return_type)
        super(name, arg_types, return_type)
      rescue FFI::NotFoundError
        define_singleton_method(name) do |*args|
          raise Z3::Exception, "Could not find #{name} in the Z3 library. It is likely that the Z3 library has wrong version."
        end
      end

      def map_type(t)
        if t.to_s =~ /\A(.*)_pointer\z/
          :pointer
        else
          t
        end
      end
    end

    ### Manually added functions gen_api can't handle [yet]
    # callback :error_handler, [:ctx_pointer, :int], :void
    callback :error_handler, [:pointer, :int], :void
    attach_function :Z3_get_version, [:pointer, :pointer, :pointer, :pointer], :void
    # Answers whether the parameter exists, and hands the value over in an out param
    attach_function :Z3_global_param_get, [:string, :pointer], :bool
    attach_function :Z3_set_error_handler, [:ctx_pointer, :error_handler], :void
    attach_function :Z3_mk_context, [:config_pointer], :ctx_pointer
    attach_function :Z3_model_eval, [:ctx_pointer, :model_pointer, :ast_pointer, :bool, :pointer], :int
    attach_function :Z3_get_finite_domain_sort_size, [:ctx_pointer, :sort_pointer, :pointer], :bool
    # Returns the length in an out param, and the string can contain \0, so it's :pointer not :string
    attach_function :Z3_get_lstring, [:ctx_pointer, :ast_pointer, :pointer], :pointer
    attach_function :Z3_mk_and, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_seq_concat, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_re_concat, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_re_union, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_re_intersect, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_string, [:ctx_pointer, :string], :ast_pointer
    attach_function :Z3_mk_or, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_atmost, [:ctx_pointer, :int, :pointer, :int], :ast_pointer
    attach_function :Z3_mk_atleast, [:ctx_pointer, :int, :pointer, :int], :ast_pointer
    attach_function :Z3_mk_pbeq, [:ctx_pointer, :int, :pointer, :pointer, :int], :ast_pointer
    attach_function :Z3_mk_pble, [:ctx_pointer, :int, :pointer, :pointer, :int], :ast_pointer
    attach_function :Z3_mk_pbge, [:ctx_pointer, :int, :pointer, :pointer, :int], :ast_pointer
    attach_function :Z3_mk_add, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_sub, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_mul, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_set_union, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_set_intersect, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_distinct, [:ctx_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_optimize_check, [:ctx_pointer, :optimize_pointer, :int, :pointer], :int
    attach_function :Z3_solver_check_assumptions, [:ctx_pointer, :solver_pointer, :int, :pointer], :int
    attach_function :Z3_substitute, [:ctx_pointer, :ast_pointer, :int, :pointer, :pointer], :ast_pointer
    # Same shape, except the `from` array is func decls and the `to` array is bodies
    # over de Bruijn variables rather than ordinary terms
    attach_function :Z3_substitute_funs, [:ctx_pointer, :ast_pointer, :int, :pointer, :pointer], :ast_pointer
    attach_function :Z3_mk_func_decl, [:ctx_pointer, :symbol_pointer, :int, :pointer, :sort_pointer], :func_decl_pointer
    attach_function :Z3_mk_app, [:ctx_pointer, :func_decl_pointer, :int, :pointer], :ast_pointer
    attach_function :Z3_mk_fresh_func_decl, [:ctx_pointer, :string, :int, :pointer, :sort_pointer], :func_decl_pointer
    # A recursive function is declared and defined in two calls, so that the body
    # passed to the second one can mention the declaration made by the first
    attach_function :Z3_mk_rec_func_decl, [:ctx_pointer, :symbol_pointer, :int, :pointer, :sort_pointer], :func_decl_pointer
    attach_function :Z3_add_rec_def, [:ctx_pointer, :func_decl_pointer, :int, :pointer, :ast_pointer], :void
    # The last two are out params - Z3 segfaults rather than skipping them if either is NULL
    attach_function :Z3_mk_enumeration_sort, [:ctx_pointer, :symbol_pointer, :int, :pointer, :pointer, :pointer], :sort_pointer
    # Same story: the constructor and the one-accessor-per-field array come back in
    # the last two params, and they're not optional either
    attach_function :Z3_mk_tuple_sort, [:ctx_pointer, :symbol_pointer, :int, :pointer, :pointer, :pointer, :pointer], :sort_pointer
    # A datatype is assembled out of Z3_constructor objects, which are heap objects with
    # a lifecycle of their own - made here, handed to Z3_mk_datatype, then freed with
    # Z3_del_constructor. Nothing else the gem wraps works that way.
    #
    # The field sorts array takes NULL for a field of the sort being declared, since
    # that sort doesn't exist yet, and sort_refs says which datatype was meant instead.
    attach_function :Z3_mk_constructor, [:ctx_pointer, :symbol_pointer, :symbol_pointer, :uint, :pointer, :pointer, :pointer], :constructor_pointer
    # The constructor array is inout - Z3 rewrites each constructor in place with its
    # declarations filled in. The sort answers for all of them afterwards, so what comes
    # back in the array is dropped and read off the sort instead.
    attach_function :Z3_mk_datatype, [:ctx_pointer, :symbol_pointer, :uint, :pointer], :sort_pointer
    # Hand-written because the constructors it frees are raw pointers rather than
    # objects, which is what the generated binding would have expected
    attach_function :Z3_del_constructor, [:ctx_pointer, :constructor_pointer], :void
    attach_function :Z3_tactic_par_or, [:ctx_pointer, :int, :pointer], :tactic_pointer
    attach_function :Z3_mk_forall_const, [:ctx_pointer, :uint, :uint, :pointer, :uint, :pointer, :ast_pointer], :ast_pointer
    attach_function :Z3_mk_exists_const, [:ctx_pointer, :uint, :uint, :pointer, :uint, :pointer, :ast_pointer], :ast_pointer
    attach_function :Z3_mk_lambda_const, [:ctx_pointer, :uint, :pointer, :ast_pointer], :ast_pointer
    # Takes coefficient and output-root arrays; gen_api cannot express an in/out array pair.
    attach_function :Z3_rcf_mk_roots, [:ctx_pointer, :uint, :pointer, :pointer], :uint
    attach_function :Z3_rcf_get_numerator_denominator, [:ctx_pointer, :rcf_num_pointer, :pointer, :pointer], :void
    attach_function :Z3_rcf_interval, [:ctx_pointer, :rcf_num_pointer, :pointer, :pointer, :pointer, :pointer, :pointer, :pointer], :int
  end
end
