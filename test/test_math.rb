# frozen_string_literal: true

require_relative 'test_helper'

# Vector, matrix, quaternion and pose functions.
class TestMath < MuJoCoTest
  IDENTITY = [1, 0, 0, 0, 1, 0, 0, 0, 1].freeze
  HALF = Math.sqrt(0.5)
  # Quarter turn around z.
  QUARTER = [HALF, 0, 0, HALF].freeze

  # Calls +name+ with a zeroed result array and returns the filled array.
  def result(size, name, *args) = zeros(size).tap { |array| mj.public_send(name, array, *args) }

  def test_standard_math_macros
    { sqrt: 0.5, exp: 0.5, sin: 0.5, cos: 0.5, tan: 0.5, asin: 0.5, acos: 0.5, tanh: 0.5, log: 0.5, log10: 0.5 }
      .each { |name, x| assert_in_delta Math.public_send(name, x), mj.public_send(:"mju_#{name}", x) }

    assert_in_delta Math.atan2(1, 2), mj.mju_atan2(1, 2)
    assert_equal [8.0, 2.5, 2.0, 3.0], [mj.mju_pow(2, 3), mj.mju_abs(-2.5), mj.mju_floor(2.5), mj.mju_ceil(2.5)]
  end

  def test_vectors_of_three
    a = [1, 2, 3]
    b = [4, 5, 6]

    assert_equal([0, 0, 0], [1.0, 2.0, 3.0].tap { |v| mj.mju_zero3(v) })
    assert_equal a, result(3, :mju_copy3, a)
    assert_equal [2, 4, 6], result(3, :mju_scl3, a, 2)
    assert_equal [5, 7, 9], result(3, :mju_add3, a, b)
    assert_equal [-3, -3, -3], result(3, :mju_sub3, a, b)
    assert_equal([5, 7, 9], a.dup.tap { |v| mj.mju_add_to3(v, b) })
    assert_equal([3, 3, 3], b.dup.tap { |v| mj.mju_sub_from3(v, a) })
    assert_equal([9, 12, 15], a.dup.tap { |v| mj.mju_add_to_scl3(v, b, 2) })
    assert_equal [9, 12, 15], result(3, :mju_add_scl3, a, b, 2)
    assert_equal [-3, 6, -3], result(3, :mju_cross, a, b)
    assert_in_delta 32, mj.mju_dot3(a, b)
    assert_in_delta Math.sqrt(27), mj.mju_dist3(a, b)
    assert_in_delta 5, mj.mju_norm3([0, 3, 4])
  end

  def test_normalization
    vector = [0, 3, 4]

    assert_in_delta 5, mj.mju_normalize3(vector)
    assert_close [0, 0.6, 0.8], vector
    assert_in_delta 2, mj.mju_normalize4(quaternion = [2, 0, 0, 0])
    assert_equal [1, 0, 0, 0], quaternion
    assert_in_delta 5, mj.mju_normalize(long = [3, 4], 2)
    assert_close [0.6, 0.8], long
  end

  def test_vectors_of_four
    assert_equal([0, 0, 0, 0], [1.0, 1, 1, 1].tap { |v| mj.mju_zero4(v) })
    assert_equal [1, 0, 0, 0], result(4, :mju_unit4)
    assert_equal [1, 2, 3, 4], result(4, :mju_copy4, [1, 2, 3, 4])
  end

  def test_vectors_of_any_size
    a = [1, -2]
    b = [3, 5]

    assert_equal([0, 0], [1.0, 2.0].tap { |v| mj.mju_zero(v, 2) })
    assert_equal [7, 7], result(2, :mju_fill, 7, 2)
    assert_equal a, result(2, :mju_copy, a, 2)
    assert_equal [2, -4], result(2, :mju_scl, a, 2, 2)
    assert_equal [4, 3], result(2, :mju_add, a, b, 2)
    assert_equal [-2, -7], result(2, :mju_sub, a, b, 2)
    assert_equal([4, 3], a.dup.tap { |v| mj.mju_add_to(v, b, 2) })
    assert_equal([2, 7], b.dup.tap { |v| mj.mju_sub_from(v, a, 2) })
    assert_equal([7, 8], a.dup.tap { |v| mj.mju_add_to_scl(v, b, 2, 2) })
    assert_equal [7, 8], result(2, :mju_add_scl, a, b, 2, 2)
    assert_equal [-1, 3, -7], [mj.mju_sum(a, 2), mj.mju_l1(a, 2), mj.mju_dot(a, b, 2)]
    assert_in_delta Math.sqrt(5), mj.mju_norm(a, 2)
  end

  def test_matrices
    mat = [1, 2, 3, 4, 5, 6]

    assert_equal [14, 32], result(2, :mju_mul_mat_vec, mat, [1, 2, 3], 2, 3)
    assert_equal [9, 12, 15], result(3, :mju_mul_mat_t_vec, mat, [1, 2], 2, 3)
    assert_equal [1, 4, 2, 5, 3, 6], result(6, :mju_transpose, mat, 2, 3)
    assert_equal [1, 2.5, 2.5, 4], result(4, :mju_symmetrize, [1, 2, 3, 4], 2)
    assert_equal [1, 0, 0, 1], result(4, :mju_eye, 2)
    assert_equal [7, 10, 15, 22], result(4, :mju_mul_mat_mat, [1, 2, 3, 4], [1, 2, 3, 4], 2, 2, 2)
    assert_equal [5, 11, 11, 25], result(4, :mju_mul_mat_mat_t, [1, 2, 3, 4], [1, 2, 3, 4], 2, 2, 2)
    assert_equal [10, 14, 14, 20], result(4, :mju_mul_mat_t_mat, [1, 2, 3, 4], [1, 2, 3, 4], 2, 2, 2)
    assert_equal [10, 14, 14, 20], result(4, :mju_sqr_mat_td, [1, 2, 3, 4], nil, 2, 2)
    assert_in_delta 27, mj.mju_mul_vec_mat_vec([1, 2], [1, 2, 3, 4], [1, 2], 2)
    assert_equal [3, 2, 1], result(3, :mju_mul_mat_vec3, [0, 0, 1, 0, 1, 0, 1, 0, 0], [1, 2, 3])
    assert_equal [2, 1, 3], result(3, :mju_mul_mat_t_vec3, [0, 1, 0, 0, 0, 1, 1, 0, 0], [1, 3, 2])
  end

  def test_nested_rows_are_flattened
    assert_equal [14, 32], result(2, :mju_mul_mat_vec, [[1, 2, 3], [4, 5, 6]], [1, 2, 3], 2, 3)
  end

  def test_transform_spatial
    moved = result(6, :mju_transform_spatial, [0, 0, 1, 0, 0, 0], 0, [1, 0, 0], [0, 0, 0], IDENTITY)

    assert_close [0, 0, 1, 0, 1, 0], moved
  end

  def test_sparse_matrices
    dense = [1, 0, 0, 2]
    values = zeros(2)
    counts = [0, 0]
    addresses = [0, 0]
    columns = [0, 0]

    assert_equal 0, mj.mju_dense2sparse(values, dense, 2, 2, counts, addresses, columns, 2)
    assert_equal [[1, 2], [1, 1], [0, 1], [0, 1]], [values, counts, addresses, columns]
    assert_equal dense, result(4, :mju_sparse2dense, values, 2, 2, counts, addresses, columns)
    assert_equal dense, result(4, :mju_sym2dense, values, 2, counts, addresses, columns)
  end

  def test_quaternions
    assert_close [0, 1, 0], result(3, :mju_rot_vec_quat, [1, 0, 0], QUARTER)
    assert_close [HALF, 0, 0, -HALF], result(4, :mju_neg_quat, QUARTER)
    assert_close [0, 0, 0, 1], result(4, :mju_mul_quat, QUARTER, QUARTER)
    assert_close [-HALF, 0, 0, HALF], result(4, :mju_mul_quat_axis, QUARTER, [0, 0, 1])
    assert_close QUARTER, result(4, :mju_axis_angle2quat, [0, 0, 1], Math::PI / 2)
    assert_close [0, 0, Math::PI / 2], result(3, :mju_quat2vel, QUARTER, 1)
    assert_close [0, 0, Math::PI / 2], result(3, :mju_sub_quat, QUARTER, [1, 0, 0, 0])
    assert_close [0, 0, 0, 0.5], result(4, :mju_deriv_quat, [1, 0, 0, 0], [0, 0, 1])
    assert_close(QUARTER, [1.0, 0, 0, 0].tap { |quat| mj.mju_quat_integrate(quat, [0, 0, Math::PI / 2], 1) })
    assert_close [HALF, 0, HALF, 0], result(4, :mju_quat_z2vec, [1, 0, 0])
    assert_close QUARTER, result(4, :mju_euler2quat, [0, 0, Math::PI / 2], 'xyz')
  end

  def test_rotation_matrices
    matrix = result(9, :mju_quat2mat, QUARTER)

    assert_close [0, -1, 0, 1, 0, 0, 0, 0, 1], matrix
    assert_close QUARTER, result(4, :mju_mat2quat, matrix)
    quat = [1.0, 0, 0, 0]
    mj.mju_mat2rot(quat, matrix)

    assert_close QUARTER, quat, 1e-6
  end

  def test_poses
    position = zeros(3)
    rotation = zeros(4)
    mj.mju_mul_pose(position, rotation, [1, 0, 0], QUARTER, [1, 0, 0], [1, 0, 0, 0])

    assert_close [1, 1, 0], position
    assert_close QUARTER, rotation
    mj.mju_neg_pose(position, rotation, [1, 0, 0], QUARTER)

    assert_close [0, 1, 0], position
    assert_close [1, 1, 0], result(3, :mju_trn_vec_pose, [1, 0, 0], QUARTER, [1, 0, 0])
  end
end
