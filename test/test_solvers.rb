# frozen_string_literal: true

require_relative 'test_helper'

# Decompositions, quadratic programs and miscellaneous functions.
class TestSolvers < MuJoCoTest
  SPD = [4, 2, 2, 3].freeze

  def test_cholesky
    factor = SPD.dup

    assert_equal 2, mj.mju_chol_factor(factor, 2, 1e-15)
    mj.mju_chol_solve(solution = zeros(2), factor, [8, 7], 2)

    assert_close [1.25, 1.5], solution
    assert_equal 2, mj.mju_chol_update(factor, [1, 0], 2, 1)
    mj.mju_chol_solve(solution, factor, [7, 5], 2)

    assert_close [1, 1], solution
  end

  def test_band_matrices
    mj.mju_dense2band(band = zeros(4), SPD, 2, 2, 0)
    mj.mju_band2dense(dense = zeros(4), band, 2, 2, 0, true)

    assert_equal SPD, dense
    mj.mju_band_mul_mat_vec(product = zeros(2), band, [1, 1], 2, 2, 0, 1, true)

    assert_equal [6, 5], product
    assert_in_delta(4.0, band[mj.mju_band_diag(0, 2, 2, 0)])
    assert_operator mj.mju_chol_factor_band(band, 2, 2, 0, 0, 0), :>, 0
    mj.mju_chol_solve_band(solution = zeros(2), band, [6, 5], 2, 2, 0)

    assert_close [1, 1], solution
  end

  def test_eigenvalues
    values = zeros(3)
    mj.mju_eig3(values, zeros(9), zeros(4), [1, 0, 0, 0, 3, 0, 0, 0, 2])

    assert_close [3, 2, 1], values
  end

  def test_box_qp
    solution = zeros(2)
    free = mj.mju_box_qp(solution, zeros(2 * 9), [0, 0], [1, 0, 0, 1], [-3, 1], 2, [-1, -1], [1, 1])

    assert_equal 1, free
    assert_close [1, -1], solution
  end

  def test_box_qp_malloc
    pointers = Array.new(7) { FFI::MemoryPointer.new(:pointer) }
    mj.mju_box_qp_malloc(*pointers.first(5), 2, *pointers.last(2))

    assert(pointers.none? { |pointer| pointer.read_pointer.null? })
    pointers.each { |pointer| mj.mju_free(pointer.read_pointer) }
  end

  def test_qp
    solution = zeros(2)
    status = mj.mju_qp(solution, zeros(4), [0] * 4, zeros(200), [1, 0, 0, 1], [-3, 0.5], 2, [-1, -1], [1, 1],
                       nil, nil, nil, 0, nil, nil)

    assert_operator status, :>=, 0
    assert_close [1, -0.5], solution, 1e-6
  end

  def test_muscles
    params = [0.75, 1.05, -1, 200, 0.5, 1.6, 1.5, 1.3, 1.2]

    assert_operator mj.mju_muscle_gain(1, 0, [0.5, 1.5], 1, params), :<, 0
    assert_kind_of Float, mj.mju_muscle_bias(1, [0.5, 1.5], 1, params)
    assert_operator mj.mju_muscle_dynamics(1, 0, [0.01, 0.04, 0]), :>, 0
  end

  def test_friction_pyramid
    mj.mju_encode_pyramid(pyramid = zeros(4), [4, 1, 0], [1, 1], 3)
    mj.mju_decode_pyramid(force = zeros(3), pyramid, [1, 1], 3)

    assert_close [4, 1, 0], force
  end

  def test_scalars
    assert_equal [1, 2, 3, -1], [mj.mju_min(1, 2), mj.mju_max(1, 2), mj.mju_clip(5, 1, 3), mj.mju_sign(-4)]
    assert_equal 3, mj.mju_round(2.6)
    assert_equal [1, 0], [mj.mju_is_bad(Float::NAN), mj.mju_is_bad(1)]
    assert_equal [1, 0], [mj.mju_is_zero([0, 0], 2), mj.mju_is_zero([0, 1], 2)]
    assert_in_delta 0.5, mj.mju_sigmoid(0.5)
    assert_in_delta 0.5, mj.mju_halton(1, 2)
    assert_operator mj.mju_spring_damper(1, 0, 10, 1, 0.1), :<, 1
    assert_kind_of Float, mj.mju_standard_normal(nil)
  end

  def test_names_and_text
    assert_equal MJOBJ_GEOM, mj.mju_str2type('geom')
    assert_equal 'geom', mj.mju_type2str(MJOBJ_GEOM)
    assert_match(/1/, mj.mju_write_num_bytes(1024))
    assert_match(/NaN|Nan|nan/, mj.mju_warning_text(MJWARN_BADQPOS, 0))
    copy = +''
    mj.mju_strncpy(copy, 'mujoco', 4)

    assert_equal 'muj', copy
  end

  def test_number_conversions
    %i[mju_f2n mju_n2f mju_d2n mju_n2d].each do |name|
      mj.public_send(name, target = zeros(2), [0.5, 1.5], 2)

      assert_equal [0.5, 1.5], target
    end
  end

  def test_sorting
    mj.mju_insertion_sort(numbers = [3.0, 1.0, 2.0], 3)
    mj.mju_insertion_sort_int(integers = [3, 1, 2], 3)

    assert_equal [[1, 2, 3], [1, 2, 3]], [numbers, integers]
  end
end
