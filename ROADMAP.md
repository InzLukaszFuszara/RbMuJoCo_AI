# ROADMAP

Cel: w wersji 1.0 gem `rb_mujoco` udostępnia 100% funkcji MuJoCo C API i niczego do nich nie dodaje.
Punktem odniesienia jest MuJoCo 4.2.0: nagłówki `mujoco.h`, `mjbatch.h` i `mjrfilament.h`,
razem 672 funkcje, w tym 15 makr z grupy „Standard math”.

## Milestones

| Milestone | Zakres | Kryterium ukończenia | Stan |
|---|---|---|---|
| M1, wersja 0.1.0 | Rdzeń: wczytanie modelu, symulacja, pamięć, błędy | Model z XML wykonuje kroki symulacji w Ruby | gotowe |
| M2, wersja 0.2.0 | Matematyka | Wyniki zgodne z wartościami policzonymi ręcznie | gotowe |
| M3, wersja 0.3.0 | Fizyka: składniki potoku, jakobiany, promienie, pochodne | Składniki dają ten sam wynik co `mj_forward` | gotowe |
| M4, wersja 0.4.0 | Edycja modelu przez `mjSpec` | Model zbudowany w Ruby kompiluje się i działa | gotowe |
| M5, wersja 0.5.0 | Pluginy, zasoby, wątki, symulacja wsadowa | Plugin i dostawca zasobów napisane w Ruby działają | gotowe |
| M6, wersja 0.6.0 | Scena abstrakcyjna, kamera, perturbacje | Scena powstaje bez karty graficznej | gotowe |
| M7, wersja 0.7.0 | Renderer OpenGL i interfejs `mjUI` | Obraz i kliknięcie sprawdzone na pikselach | gotowe |
| M8, wersja 0.8.0 | Renderer Filament (Vulkan) i przykład w GTK 4 | Testy wizualne według VISUAL.md bez ERROR | gotowe |
| M9, wersja 0.9.0 | Zmienne globalne, callbacki, 100% funkcji wywołanych w testach | `rake coverage` nie zgłasza braków | gotowe |
| M10, wersja 1.0.0 | Wydanie | Przegląd kodu, sprawdzenie na macOS i Windows, publikacja na RubyGems | gotowe, publikacja na RubyGems czeka na właściciela |

Kod wersji od 0.1.0 do 0.9.0 powstał razem, dlatego pierwsza wersja gemu w repozytorium to 0.9.0.
Podział na wersje pokazuje kolejność prac i zakres testów.

## Reguła nazw

Metoda Ruby zachowuje prefiks z C, a reszta nazwy przechodzi na `snake_case`: `mj_loadXML` to `MuJoCo.mj_load_xml`.
Prefiks zostaje, bo bez niego nazwy się powtarzają, na przykład `mj_copyData` i `mjv_copyData`.

<!-- Tabele poniżej zapisuje `rake roadmap`. -->

## Funkcje w wersjach

| Wersja | Grupy funkcji | Funkcje | Razem | Pokrycie API |
|---|---|---:|---:|---:|
| 0.1.0 | Virtual file system, Asset cache, Parse and compile, Main simulation, Initialization, Error and memory | 84 | 84 | 12.5% |
| 0.2.0 | Standard math, Vector math, Sparse math, Quaternions, Poses, Decompositions / Solvers, Miscellaneous | 121 | 205 | 30.5% |
| 0.3.0 | Components, Sub components, Support, Ray casting, Derivatives, Printing, Signed Distance Functions | 116 | 321 | 47.8% |
| 0.4.0 | Attachment, Tree elements, Non-tree elements, Set actuator parameters, Assets, Find and get utilities, Attribute setters, Attribute getters, Spec utilities, Element initialization, Element casting | 150 | 471 | 70.1% |
| 0.5.0 | Plugins, Resources, Threads, Batched simulation | 52 | 523 | 77.8% |
| 0.6.0 | Interaction, Visualization | 33 | 556 | 82.7% |
| 0.7.0 | OpenGL rendering, UI framework | 36 | 592 | 88.1% |
| 0.8.0 | Filament rendering | 80 | 672 | 100.0% |

## Wersja 0.1.0

### Virtual file system

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_defaultVFS` | `MuJoCo.mj_default_vfs` |
| `mj_mountVFS` | `MuJoCo.mj_mount_vfs` |
| `mj_unmountVFS` | `MuJoCo.mj_unmount_vfs` |
| `mj_addFileVFS` | `MuJoCo.mj_add_file_vfs` |
| `mj_addBufferVFS` | `MuJoCo.mj_add_buffer_vfs` |
| `mj_deleteFileVFS` | `MuJoCo.mj_delete_file_vfs` |
| `mj_containsBufferVFS` | `MuJoCo.mj_contains_buffer_vfs` |
| `mj_containsFileVFS` | `MuJoCo.mj_contains_file_vfs` |
| `mj_deleteVFS` | `MuJoCo.mj_delete_vfs` |

### Asset cache

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_getCacheSize` | `MuJoCo.mj_get_cache_size` |
| `mj_getCacheCapacity` | `MuJoCo.mj_get_cache_capacity` |
| `mj_setCacheCapacity` | `MuJoCo.mj_set_cache_capacity` |
| `mj_getCache` | `MuJoCo.mj_get_cache` |
| `mj_clearCache` | `MuJoCo.mj_clear_cache` |

### Parse and compile

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_loadXML` | `MuJoCo.mj_load_xml` |
| `mj_parseXML` | `MuJoCo.mj_parse_xml` |
| `mj_parseXMLString` | `MuJoCo.mj_parse_xml_string` |
| `mj_parse` | `MuJoCo.mj_parse` |
| `mj_encode` | `MuJoCo.mj_encode` |
| `mj_compile` | `MuJoCo.mj_compile` |
| `mj_copyBack` | `MuJoCo.mj_copy_back` |
| `mj_recompile` | `MuJoCo.mj_recompile` |
| `mj_loadTexture` | `MuJoCo.mj_load_texture` |
| `mj_embedAssets` | `MuJoCo.mj_embed_assets` |
| `mj_saveLastXML` | `MuJoCo.mj_save_last_xml` |
| `mj_freeLastXML` | `MuJoCo.mj_free_last_xml` |
| `mj_saveXMLString` | `MuJoCo.mj_save_xml_string` |
| `mj_saveXML` | `MuJoCo.mj_save_xml` |
| `mju_getXMLDependencies` | `MuJoCo.mju_get_xml_dependencies` |

### Main simulation

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_step` | `MuJoCo.mj_step` |
| `mj_step1` | `MuJoCo.mj_step1` |
| `mj_step2` | `MuJoCo.mj_step2` |
| `mj_forward` | `MuJoCo.mj_forward` |
| `mj_inverse` | `MuJoCo.mj_inverse` |
| `mj_forwardSkip` | `MuJoCo.mj_forward_skip` |
| `mj_inverseSkip` | `MuJoCo.mj_inverse_skip` |

### Initialization

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_defaultLROpt` | `MuJoCo.mj_default_lr_opt` |
| `mj_defaultSolRefImp` | `MuJoCo.mj_default_sol_ref_imp` |
| `mj_defaultOption` | `MuJoCo.mj_default_option` |
| `mj_defaultVisual` | `MuJoCo.mj_default_visual` |
| `mj_copyModel` | `MuJoCo.mj_copy_model` |
| `mj_saveModel` | `MuJoCo.mj_save_model` |
| `mj_loadModel` | `MuJoCo.mj_load_model` |
| `mj_loadModelBuffer` | `MuJoCo.mj_load_model_buffer` |
| `mj_deleteModel` | `MuJoCo.mj_delete_model` |
| `mj_sizeModel` | `MuJoCo.mj_size_model` |
| `mj_makeData` | `MuJoCo.mj_make_data` |
| `mj_copyData` | `MuJoCo.mj_copy_data` |
| `mjv_copyData` | `MuJoCo.mjv_copy_data` |
| `mj_resetCtrl` | `MuJoCo.mj_reset_ctrl` |
| `mj_resetData` | `MuJoCo.mj_reset_data` |
| `mj_resetDataDebug` | `MuJoCo.mj_reset_data_debug` |
| `mj_resetDataKeyframe` | `MuJoCo.mj_reset_data_keyframe` |
| `mj_markStack` | `MuJoCo.mj_mark_stack` |
| `mj_freeStack` | `MuJoCo.mj_free_stack` |
| `mj_stackAllocByte` | `MuJoCo.mj_stack_alloc_byte` |
| `mj_stackAllocNum` | `MuJoCo.mj_stack_alloc_num` |
| `mj_stackAllocInt` | `MuJoCo.mj_stack_alloc_int` |
| `mj_deleteData` | `MuJoCo.mj_delete_data` |
| `mj_resetCallbacks` | `MuJoCo.mj_reset_callbacks` |
| `mj_setConst` | `MuJoCo.mj_set_const` |
| `mj_setLengthRange` | `MuJoCo.mj_set_length_range` |
| `mj_makeSpec` | `MuJoCo.mj_make_spec` |
| `mj_copySpec` | `MuJoCo.mj_copy_spec` |
| `mj_deleteSpec` | `MuJoCo.mj_delete_spec` |
| `mjs_activatePlugin` | `MuJoCo.mjs_activate_plugin` |
| `mjs_setDeepCopy` | `MuJoCo.mjs_set_deep_copy` |

### Error and memory

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_error` | `MuJoCo.mju_error` |
| `mju_warning` | `MuJoCo.mju_warning` |
| `mju_clearHandlers` | `MuJoCo.mju_clear_handlers` |
| `mju_setLogHandler` | `MuJoCo.mju_set_log_handler` |
| `mju_getLogConfig` | `MuJoCo.mju_get_log_config` |
| `mju_setLogConfig` | `MuJoCo.mju_set_log_config` |
| `mju_info` | `MuJoCo.mju_info` |
| `mju_message` | `MuJoCo.mju_message` |
| `mju_malloc` | `MuJoCo.mju_malloc` |
| `mju_free` | `MuJoCo.mju_free` |
| `mj_warning` | `MuJoCo.mj_warning` |
| `mju_writeLog` | `MuJoCo.mju_write_log` |
| `mjs_getError` | `MuJoCo.mjs_get_error` |
| `mjs_getTimer` | `MuJoCo.mjs_get_timer` |
| `mjs_isWarning` | `MuJoCo.mjs_is_warning` |
| `mjs_numWarnings` | `MuJoCo.mjs_num_warnings` |
| `mjs_getWarning` | `MuJoCo.mjs_get_warning` |

## Wersja 0.2.0

### Standard math

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_sqrt` | `MuJoCo.mju_sqrt` |
| `mju_exp` | `MuJoCo.mju_exp` |
| `mju_sin` | `MuJoCo.mju_sin` |
| `mju_cos` | `MuJoCo.mju_cos` |
| `mju_tan` | `MuJoCo.mju_tan` |
| `mju_asin` | `MuJoCo.mju_asin` |
| `mju_acos` | `MuJoCo.mju_acos` |
| `mju_atan2` | `MuJoCo.mju_atan2` |
| `mju_tanh` | `MuJoCo.mju_tanh` |
| `mju_pow` | `MuJoCo.mju_pow` |
| `mju_abs` | `MuJoCo.mju_abs` |
| `mju_log` | `MuJoCo.mju_log` |
| `mju_log10` | `MuJoCo.mju_log10` |
| `mju_floor` | `MuJoCo.mju_floor` |
| `mju_ceil` | `MuJoCo.mju_ceil` |

### Vector math

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_zero3` | `MuJoCo.mju_zero3` |
| `mju_copy3` | `MuJoCo.mju_copy3` |
| `mju_scl3` | `MuJoCo.mju_scl3` |
| `mju_add3` | `MuJoCo.mju_add3` |
| `mju_sub3` | `MuJoCo.mju_sub3` |
| `mju_addTo3` | `MuJoCo.mju_add_to3` |
| `mju_subFrom3` | `MuJoCo.mju_sub_from3` |
| `mju_addToScl3` | `MuJoCo.mju_add_to_scl3` |
| `mju_addScl3` | `MuJoCo.mju_add_scl3` |
| `mju_normalize3` | `MuJoCo.mju_normalize3` |
| `mju_norm3` | `MuJoCo.mju_norm3` |
| `mju_dot3` | `MuJoCo.mju_dot3` |
| `mju_dist3` | `MuJoCo.mju_dist3` |
| `mju_mulMatVec3` | `MuJoCo.mju_mul_mat_vec3` |
| `mju_mulMatTVec3` | `MuJoCo.mju_mul_mat_t_vec3` |
| `mju_cross` | `MuJoCo.mju_cross` |
| `mju_zero4` | `MuJoCo.mju_zero4` |
| `mju_unit4` | `MuJoCo.mju_unit4` |
| `mju_copy4` | `MuJoCo.mju_copy4` |
| `mju_normalize4` | `MuJoCo.mju_normalize4` |
| `mju_zero` | `MuJoCo.mju_zero` |
| `mju_fill` | `MuJoCo.mju_fill` |
| `mju_copy` | `MuJoCo.mju_copy` |
| `mju_sum` | `MuJoCo.mju_sum` |
| `mju_L1` | `MuJoCo.mju_l1` |
| `mju_scl` | `MuJoCo.mju_scl` |
| `mju_add` | `MuJoCo.mju_add` |
| `mju_sub` | `MuJoCo.mju_sub` |
| `mju_addTo` | `MuJoCo.mju_add_to` |
| `mju_subFrom` | `MuJoCo.mju_sub_from` |
| `mju_addToScl` | `MuJoCo.mju_add_to_scl` |
| `mju_addScl` | `MuJoCo.mju_add_scl` |
| `mju_normalize` | `MuJoCo.mju_normalize` |
| `mju_norm` | `MuJoCo.mju_norm` |
| `mju_dot` | `MuJoCo.mju_dot` |
| `mju_mulMatVec` | `MuJoCo.mju_mul_mat_vec` |
| `mju_mulMatTVec` | `MuJoCo.mju_mul_mat_t_vec` |
| `mju_mulVecMatVec` | `MuJoCo.mju_mul_vec_mat_vec` |
| `mju_transpose` | `MuJoCo.mju_transpose` |
| `mju_symmetrize` | `MuJoCo.mju_symmetrize` |
| `mju_eye` | `MuJoCo.mju_eye` |
| `mju_mulMatMat` | `MuJoCo.mju_mul_mat_mat` |
| `mju_mulMatMatT` | `MuJoCo.mju_mul_mat_mat_t` |
| `mju_mulMatTMat` | `MuJoCo.mju_mul_mat_t_mat` |
| `mju_sqrMatTD` | `MuJoCo.mju_sqr_mat_td` |
| `mju_transformSpatial` | `MuJoCo.mju_transform_spatial` |

### Sparse math

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_dense2sparse` | `MuJoCo.mju_dense2sparse` |
| `mju_sparse2dense` | `MuJoCo.mju_sparse2dense` |
| `mju_sym2dense` | `MuJoCo.mju_sym2dense` |

### Quaternions

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_rotVecQuat` | `MuJoCo.mju_rot_vec_quat` |
| `mju_negQuat` | `MuJoCo.mju_neg_quat` |
| `mju_mulQuat` | `MuJoCo.mju_mul_quat` |
| `mju_mulQuatAxis` | `MuJoCo.mju_mul_quat_axis` |
| `mju_axisAngle2Quat` | `MuJoCo.mju_axis_angle2quat` |
| `mju_quat2Vel` | `MuJoCo.mju_quat2vel` |
| `mju_subQuat` | `MuJoCo.mju_sub_quat` |
| `mju_quat2Mat` | `MuJoCo.mju_quat2mat` |
| `mju_mat2Quat` | `MuJoCo.mju_mat2quat` |
| `mju_derivQuat` | `MuJoCo.mju_deriv_quat` |
| `mju_quatIntegrate` | `MuJoCo.mju_quat_integrate` |
| `mju_quatZ2Vec` | `MuJoCo.mju_quat_z2vec` |
| `mju_mat2Rot` | `MuJoCo.mju_mat2rot` |
| `mju_euler2Quat` | `MuJoCo.mju_euler2quat` |

### Poses

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_mulPose` | `MuJoCo.mju_mul_pose` |
| `mju_negPose` | `MuJoCo.mju_neg_pose` |
| `mju_trnVecPose` | `MuJoCo.mju_trn_vec_pose` |

### Decompositions / Solvers

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_cholFactor` | `MuJoCo.mju_chol_factor` |
| `mju_cholSolve` | `MuJoCo.mju_chol_solve` |
| `mju_cholUpdate` | `MuJoCo.mju_chol_update` |
| `mju_cholFactorBand` | `MuJoCo.mju_chol_factor_band` |
| `mju_cholSolveBand` | `MuJoCo.mju_chol_solve_band` |
| `mju_band2Dense` | `MuJoCo.mju_band2dense` |
| `mju_dense2Band` | `MuJoCo.mju_dense2band` |
| `mju_bandMulMatVec` | `MuJoCo.mju_band_mul_mat_vec` |
| `mju_bandDiag` | `MuJoCo.mju_band_diag` |
| `mju_eig3` | `MuJoCo.mju_eig3` |
| `mju_boxQP` | `MuJoCo.mju_box_qp` |
| `mju_boxQPmalloc` | `MuJoCo.mju_box_qp_malloc` |
| `mju_QP` | `MuJoCo.mju_qp` |

### Miscellaneous

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_muscleGain` | `MuJoCo.mju_muscle_gain` |
| `mju_muscleBias` | `MuJoCo.mju_muscle_bias` |
| `mju_muscleDynamics` | `MuJoCo.mju_muscle_dynamics` |
| `mju_encodePyramid` | `MuJoCo.mju_encode_pyramid` |
| `mju_decodePyramid` | `MuJoCo.mju_decode_pyramid` |
| `mju_springDamper` | `MuJoCo.mju_spring_damper` |
| `mju_min` | `MuJoCo.mju_min` |
| `mju_max` | `MuJoCo.mju_max` |
| `mju_clip` | `MuJoCo.mju_clip` |
| `mju_sign` | `MuJoCo.mju_sign` |
| `mju_round` | `MuJoCo.mju_round` |
| `mju_type2Str` | `MuJoCo.mju_type2str` |
| `mju_str2Type` | `MuJoCo.mju_str2type` |
| `mju_writeNumBytes` | `MuJoCo.mju_write_num_bytes` |
| `mju_warningText` | `MuJoCo.mju_warning_text` |
| `mju_isBad` | `MuJoCo.mju_is_bad` |
| `mju_isZero` | `MuJoCo.mju_is_zero` |
| `mju_standardNormal` | `MuJoCo.mju_standard_normal` |
| `mju_f2n` | `MuJoCo.mju_f2n` |
| `mju_n2f` | `MuJoCo.mju_n2f` |
| `mju_d2n` | `MuJoCo.mju_d2n` |
| `mju_n2d` | `MuJoCo.mju_n2d` |
| `mju_insertionSort` | `MuJoCo.mju_insertion_sort` |
| `mju_insertionSortInt` | `MuJoCo.mju_insertion_sort_int` |
| `mju_Halton` | `MuJoCo.mju_halton` |
| `mju_strncpy` | `MuJoCo.mju_strncpy` |
| `mju_sigmoid` | `MuJoCo.mju_sigmoid` |

## Wersja 0.3.0

### Components

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_fwdKinematics` | `MuJoCo.mj_fwd_kinematics` |
| `mj_fwdPosition` | `MuJoCo.mj_fwd_position` |
| `mj_fwdVelocity` | `MuJoCo.mj_fwd_velocity` |
| `mj_fwdActuation` | `MuJoCo.mj_fwd_actuation` |
| `mj_fwdAcceleration` | `MuJoCo.mj_fwd_acceleration` |
| `mj_fwdConstraint` | `MuJoCo.mj_fwd_constraint` |
| `mj_Euler` | `MuJoCo.mj_euler` |
| `mj_RungeKutta` | `MuJoCo.mj_runge_kutta` |
| `mj_implicit` | `MuJoCo.mj_implicit` |
| `mj_invPosition` | `MuJoCo.mj_inv_position` |
| `mj_invVelocity` | `MuJoCo.mj_inv_velocity` |
| `mj_invConstraint` | `MuJoCo.mj_inv_constraint` |
| `mj_compareFwdInv` | `MuJoCo.mj_compare_fwd_inv` |

### Sub components

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_sensorPos` | `MuJoCo.mj_sensor_pos` |
| `mj_sensorVel` | `MuJoCo.mj_sensor_vel` |
| `mj_sensorAcc` | `MuJoCo.mj_sensor_acc` |
| `mj_energyPos` | `MuJoCo.mj_energy_pos` |
| `mj_energyVel` | `MuJoCo.mj_energy_vel` |
| `mj_checkPos` | `MuJoCo.mj_check_pos` |
| `mj_checkVel` | `MuJoCo.mj_check_vel` |
| `mj_checkAcc` | `MuJoCo.mj_check_acc` |
| `mj_kinematics` | `MuJoCo.mj_kinematics` |
| `mj_comPos` | `MuJoCo.mj_com_pos` |
| `mj_camlight` | `MuJoCo.mj_camlight` |
| `mj_flex` | `MuJoCo.mj_flex` |
| `mj_tendon` | `MuJoCo.mj_tendon` |
| `mj_transmission` | `MuJoCo.mj_transmission` |
| `mj_crb` | `MuJoCo.mj_crb` |
| `mj_makeM` | `MuJoCo.mj_make_m` |
| `mj_factorM` | `MuJoCo.mj_factor_m` |
| `mj_solveM` | `MuJoCo.mj_solve_m` |
| `mj_solveM2` | `MuJoCo.mj_solve_m2` |
| `mj_comVel` | `MuJoCo.mj_com_vel` |
| `mj_passive` | `MuJoCo.mj_passive` |
| `mj_subtreeVel` | `MuJoCo.mj_subtree_vel` |
| `mj_rne` | `MuJoCo.mj_rne` |
| `mj_rnePostConstraint` | `MuJoCo.mj_rne_post_constraint` |
| `mj_maxContact` | `MuJoCo.mj_max_contact` |
| `mj_collision` | `MuJoCo.mj_collision` |
| `mj_makeConstraint` | `MuJoCo.mj_make_constraint` |
| `mj_island` | `MuJoCo.mj_island` |
| `mj_projectConstraint` | `MuJoCo.mj_project_constraint` |
| `mj_referenceConstraint` | `MuJoCo.mj_reference_constraint` |
| `mj_constraintUpdate` | `MuJoCo.mj_constraint_update` |

### Support

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_stateSize` | `MuJoCo.mj_state_size` |
| `mj_getState` | `MuJoCo.mj_get_state` |
| `mj_extractState` | `MuJoCo.mj_extract_state` |
| `mj_setState` | `MuJoCo.mj_set_state` |
| `mj_copyState` | `MuJoCo.mj_copy_state` |
| `mj_readCtrl` | `MuJoCo.mj_read_ctrl` |
| `mj_readSensor` | `MuJoCo.mj_read_sensor` |
| `mj_initCtrlHistory` | `MuJoCo.mj_init_ctrl_history` |
| `mj_initSensorHistory` | `MuJoCo.mj_init_sensor_history` |
| `mj_setKeyframe` | `MuJoCo.mj_set_keyframe` |
| `mj_addContact` | `MuJoCo.mj_add_contact` |
| `mj_isPyramidal` | `MuJoCo.mj_is_pyramidal` |
| `mj_isSparse` | `MuJoCo.mj_is_sparse` |
| `mj_isDual` | `MuJoCo.mj_is_dual` |
| `mj_mulJacVec` | `MuJoCo.mj_mul_jac_vec` |
| `mj_mulJacTVec` | `MuJoCo.mj_mul_jac_t_vec` |
| `mj_jac` | `MuJoCo.mj_jac` |
| `mj_jacBody` | `MuJoCo.mj_jac_body` |
| `mj_jacBodyCom` | `MuJoCo.mj_jac_body_com` |
| `mj_jacSubtreeCom` | `MuJoCo.mj_jac_subtree_com` |
| `mj_jacGeom` | `MuJoCo.mj_jac_geom` |
| `mj_jacSite` | `MuJoCo.mj_jac_site` |
| `mj_jacPointAxis` | `MuJoCo.mj_jac_point_axis` |
| `mj_jacDot` | `MuJoCo.mj_jac_dot` |
| `mj_angmomMat` | `MuJoCo.mj_angmom_mat` |
| `mj_name2id` | `MuJoCo.mj_name2id` |
| `mj_id2name` | `MuJoCo.mj_id2name` |
| `mj_actuatorInputName` | `MuJoCo.mj_actuator_input_name` |
| `mj_fullM` | `MuJoCo.mj_full_m` |
| `mj_mulM` | `MuJoCo.mj_mul_m` |
| `mj_mulM2` | `MuJoCo.mj_mul_m2` |
| `mj_addM` | `MuJoCo.mj_add_m` |
| `mj_applyFT` | `MuJoCo.mj_apply_ft` |
| `mj_objectVelocity` | `MuJoCo.mj_object_velocity` |
| `mj_objectAcceleration` | `MuJoCo.mj_object_acceleration` |
| `mj_geomDistance` | `MuJoCo.mj_geom_distance` |
| `mj_insideSite` | `MuJoCo.mj_inside_site` |
| `mj_contactForce` | `MuJoCo.mj_contact_force` |
| `mj_differentiatePos` | `MuJoCo.mj_differentiate_pos` |
| `mj_integratePos` | `MuJoCo.mj_integrate_pos` |
| `mj_normalizeQuat` | `MuJoCo.mj_normalize_quat` |
| `mj_local2Global` | `MuJoCo.mj_local2global` |
| `mj_getTotalmass` | `MuJoCo.mj_get_totalmass` |
| `mj_setTotalmass` | `MuJoCo.mj_set_totalmass` |
| `mj_getPluginConfig` | `MuJoCo.mj_get_plugin_config` |
| `mj_loadPluginLibrary` | `MuJoCo.mj_load_plugin_library` |
| `mj_loadAllPluginLibraries` | `MuJoCo.mj_load_all_plugin_libraries` |
| `mj_version` | `MuJoCo.mj_version` |
| `mj_versionString` | `MuJoCo.mj_version_string` |

### Ray casting

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_ray` | `MuJoCo.mj_ray` |
| `mj_multiRay` | `MuJoCo.mj_multi_ray` |
| `mj_rayHfield` | `MuJoCo.mj_ray_hfield` |
| `mj_rayMesh` | `MuJoCo.mj_ray_mesh` |
| `mju_rayGeom` | `MuJoCo.mju_ray_geom` |
| `mj_rayFlex` | `MuJoCo.mj_ray_flex` |
| `mju_raySkin` | `MuJoCo.mju_ray_skin` |

### Derivatives

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjd_transitionFD` | `MuJoCo.mjd_transition_fd` |
| `mjd_inverseFD` | `MuJoCo.mjd_inverse_fd` |
| `mjd_subQuat` | `MuJoCo.mjd_sub_quat` |
| `mjd_quatIntegrate` | `MuJoCo.mjd_quat_integrate` |

### Printing

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mj_printFormattedModel` | `MuJoCo.mj_print_formatted_model` |
| `mj_printModel` | `MuJoCo.mj_print_model` |
| `mj_printFormattedData` | `MuJoCo.mj_print_formatted_data` |
| `mj_printData` | `MuJoCo.mj_print_data` |
| `mju_printMat` | `MuJoCo.mju_print_mat` |
| `mju_printMatSparse` | `MuJoCo.mju_print_mat_sparse` |
| `mj_printSchema` | `MuJoCo.mj_print_schema` |
| `mj_printScene` | `MuJoCo.mj_print_scene` |
| `mj_printFormattedScene` | `MuJoCo.mj_print_formatted_scene` |

### Signed Distance Functions

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjc_getSDF` | `MuJoCo.mjc_get_sdf` |
| `mjc_distance` | `MuJoCo.mjc_distance` |
| `mjc_gradient` | `MuJoCo.mjc_gradient` |

## Wersja 0.4.0

### Attachment

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_attach` | `MuJoCo.mjs_attach` |

### Tree elements

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_addBody` | `MuJoCo.mjs_add_body` |
| `mjs_addSite` | `MuJoCo.mjs_add_site` |
| `mjs_addJoint` | `MuJoCo.mjs_add_joint` |
| `mjs_addFreeJoint` | `MuJoCo.mjs_add_free_joint` |
| `mjs_addGeom` | `MuJoCo.mjs_add_geom` |
| `mjs_addCamera` | `MuJoCo.mjs_add_camera` |
| `mjs_addLight` | `MuJoCo.mjs_add_light` |
| `mjs_addFrame` | `MuJoCo.mjs_add_frame` |
| `mjs_delete` | `MuJoCo.mjs_delete` |

### Non-tree elements

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_addActuator` | `MuJoCo.mjs_add_actuator` |
| `mjs_addSensor` | `MuJoCo.mjs_add_sensor` |
| `mjs_addFlex` | `MuJoCo.mjs_add_flex` |
| `mjs_addFlexDefault` | `MuJoCo.mjs_add_flex_default` |
| `mjs_makeFlex` | `MuJoCo.mjs_make_flex` |
| `mjs_makeFlexDefault` | `MuJoCo.mjs_make_flex_default` |
| `mjs_addPair` | `MuJoCo.mjs_add_pair` |
| `mjs_addExclude` | `MuJoCo.mjs_add_exclude` |
| `mjs_addEquality` | `MuJoCo.mjs_add_equality` |
| `mjs_addTendon` | `MuJoCo.mjs_add_tendon` |
| `mjs_wrapSite` | `MuJoCo.mjs_wrap_site` |
| `mjs_wrapGeom` | `MuJoCo.mjs_wrap_geom` |
| `mjs_wrapJoint` | `MuJoCo.mjs_wrap_joint` |
| `mjs_wrapPulley` | `MuJoCo.mjs_wrap_pulley` |
| `mjs_addNumeric` | `MuJoCo.mjs_add_numeric` |
| `mjs_addText` | `MuJoCo.mjs_add_text` |
| `mjs_addTuple` | `MuJoCo.mjs_add_tuple` |
| `mjs_addKey` | `MuJoCo.mjs_add_key` |
| `mjs_addPlugin` | `MuJoCo.mjs_add_plugin` |
| `mjs_addDefault` | `MuJoCo.mjs_add_default` |

### Set actuator parameters

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_setToMotor` | `MuJoCo.mjs_set_to_motor` |
| `mjs_setToPosition` | `MuJoCo.mjs_set_to_position` |
| `mjs_setToIntVelocity` | `MuJoCo.mjs_set_to_int_velocity` |
| `mjs_setToVelocity` | `MuJoCo.mjs_set_to_velocity` |
| `mjs_setToOrientation` | `MuJoCo.mjs_set_to_orientation` |
| `mjs_setToPID` | `MuJoCo.mjs_set_to_pid` |
| `mjs_setToDamper` | `MuJoCo.mjs_set_to_damper` |
| `mjs_setToCylinder` | `MuJoCo.mjs_set_to_cylinder` |
| `mjs_setToMuscle` | `MuJoCo.mjs_set_to_muscle` |
| `mjs_setToAdhesion` | `MuJoCo.mjs_set_to_adhesion` |
| `mjs_setToDCMotor` | `MuJoCo.mjs_set_to_dc_motor` |

### Assets

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_addMesh` | `MuJoCo.mjs_add_mesh` |
| `mjs_addHField` | `MuJoCo.mjs_add_hfield` |
| `mjs_addSkin` | `MuJoCo.mjs_add_skin` |
| `mjs_addTexture` | `MuJoCo.mjs_add_texture` |
| `mjs_addMaterial` | `MuJoCo.mjs_add_material` |
| `mjs_makeMesh` | `MuJoCo.mjs_make_mesh` |

### Find and get utilities

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_getSpec` | `MuJoCo.mjs_get_spec` |
| `mjs_getOriginSpec` | `MuJoCo.mjs_get_origin_spec` |
| `mjs_getCompiler` | `MuJoCo.mjs_get_compiler` |
| `mjs_findSpec` | `MuJoCo.mjs_find_spec` |
| `mjs_findBody` | `MuJoCo.mjs_find_body` |
| `mjs_findElement` | `MuJoCo.mjs_find_element` |
| `mjs_findChild` | `MuJoCo.mjs_find_child` |
| `mjs_getParent` | `MuJoCo.mjs_get_parent` |
| `mjs_getFrame` | `MuJoCo.mjs_get_frame` |
| `mjs_findFrame` | `MuJoCo.mjs_find_frame` |
| `mjs_getDefault` | `MuJoCo.mjs_get_default` |
| `mjs_findDefault` | `MuJoCo.mjs_find_default` |
| `mjs_getSpecDefault` | `MuJoCo.mjs_get_spec_default` |
| `mjs_getId` | `MuJoCo.mjs_get_id` |
| `mjs_firstChild` | `MuJoCo.mjs_first_child` |
| `mjs_nextChild` | `MuJoCo.mjs_next_child` |
| `mjs_firstElement` | `MuJoCo.mjs_first_element` |
| `mjs_nextElement` | `MuJoCo.mjs_next_element` |
| `mjs_getWrapTarget` | `MuJoCo.mjs_get_wrap_target` |
| `mjs_getWrapSideSite` | `MuJoCo.mjs_get_wrap_side_site` |
| `mjs_getWrapDivisor` | `MuJoCo.mjs_get_wrap_divisor` |
| `mjs_getWrapCoef` | `MuJoCo.mjs_get_wrap_coef` |

### Attribute setters

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_setName` | `MuJoCo.mjs_set_name` |
| `mjs_setBuffer` | `MuJoCo.mjs_set_buffer` |
| `mjs_setString` | `MuJoCo.mjs_set_string` |
| `mjs_setStringVec` | `MuJoCo.mjs_set_string_vec` |
| `mjs_setInStringVec` | `MuJoCo.mjs_set_in_string_vec` |
| `mjs_appendString` | `MuJoCo.mjs_append_string` |
| `mjs_setInt` | `MuJoCo.mjs_set_int` |
| `mjs_appendIntVec` | `MuJoCo.mjs_append_int_vec` |
| `mjs_setFloat` | `MuJoCo.mjs_set_float` |
| `mjs_appendFloatVec` | `MuJoCo.mjs_append_float_vec` |
| `mjs_setDouble` | `MuJoCo.mjs_set_double` |
| `mjs_setPluginAttributes` | `MuJoCo.mjs_set_plugin_attributes` |

### Attribute getters

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_getName` | `MuJoCo.mjs_get_name` |
| `mjs_getString` | `MuJoCo.mjs_get_string` |
| `mjs_getInStringVec` | `MuJoCo.mjs_get_in_string_vec` |
| `mjs_getDouble` | `MuJoCo.mjs_get_double` |
| `mjs_getWrapNum` | `MuJoCo.mjs_get_wrap_num` |
| `mjs_getWrap` | `MuJoCo.mjs_get_wrap` |
| `mjs_getPluginAttributes` | `MuJoCo.mjs_get_plugin_attributes` |

### Spec utilities

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_setDefault` | `MuJoCo.mjs_set_default` |
| `mjs_setFrame` | `MuJoCo.mjs_set_frame` |
| `mjs_resolveOrientation` | `MuJoCo.mjs_resolve_orientation` |
| `mjs_fuseStatic` | `MuJoCo.mjs_fuse_static` |
| `mjs_discardVisual` | `MuJoCo.mjs_discard_visual` |
| `mjs_dedupAssets` | `MuJoCo.mjs_dedup_assets` |
| `mjs_adoptInertial` | `MuJoCo.mjs_adopt_inertial` |
| `mjs_bodyToFrame` | `MuJoCo.mjs_body_to_frame` |
| `mjs_setUserValue` | `MuJoCo.mjs_set_user_value` |
| `mjs_setUserValueWithCleanup` | `MuJoCo.mjs_set_user_value_with_cleanup` |
| `mjs_getUserValue` | `MuJoCo.mjs_get_user_value` |
| `mjs_deleteUserValue` | `MuJoCo.mjs_delete_user_value` |
| `mjs_sensorDim` | `MuJoCo.mjs_sensor_dim` |

### Element initialization

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_defaultSpec` | `MuJoCo.mjs_default_spec` |
| `mjs_defaultOrientation` | `MuJoCo.mjs_default_orientation` |
| `mjs_defaultBody` | `MuJoCo.mjs_default_body` |
| `mjs_defaultFrame` | `MuJoCo.mjs_default_frame` |
| `mjs_defaultJoint` | `MuJoCo.mjs_default_joint` |
| `mjs_defaultGeom` | `MuJoCo.mjs_default_geom` |
| `mjs_defaultSite` | `MuJoCo.mjs_default_site` |
| `mjs_defaultCamera` | `MuJoCo.mjs_default_camera` |
| `mjs_defaultLight` | `MuJoCo.mjs_default_light` |
| `mjs_defaultFlex` | `MuJoCo.mjs_default_flex` |
| `mjs_defaultMesh` | `MuJoCo.mjs_default_mesh` |
| `mjs_defaultHField` | `MuJoCo.mjs_default_hfield` |
| `mjs_defaultSkin` | `MuJoCo.mjs_default_skin` |
| `mjs_defaultTexture` | `MuJoCo.mjs_default_texture` |
| `mjs_defaultMaterial` | `MuJoCo.mjs_default_material` |
| `mjs_defaultPair` | `MuJoCo.mjs_default_pair` |
| `mjs_defaultEquality` | `MuJoCo.mjs_default_equality` |
| `mjs_defaultTendon` | `MuJoCo.mjs_default_tendon` |
| `mjs_defaultActuator` | `MuJoCo.mjs_default_actuator` |
| `mjs_defaultSensor` | `MuJoCo.mjs_default_sensor` |
| `mjs_defaultNumeric` | `MuJoCo.mjs_default_numeric` |
| `mjs_defaultText` | `MuJoCo.mjs_default_text` |
| `mjs_defaultTuple` | `MuJoCo.mjs_default_tuple` |
| `mjs_defaultKey` | `MuJoCo.mjs_default_key` |
| `mjs_defaultPlugin` | `MuJoCo.mjs_default_plugin` |

### Element casting

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjs_asBody` | `MuJoCo.mjs_as_body` |
| `mjs_asGeom` | `MuJoCo.mjs_as_geom` |
| `mjs_asJoint` | `MuJoCo.mjs_as_joint` |
| `mjs_asSite` | `MuJoCo.mjs_as_site` |
| `mjs_asCamera` | `MuJoCo.mjs_as_camera` |
| `mjs_asLight` | `MuJoCo.mjs_as_light` |
| `mjs_asFrame` | `MuJoCo.mjs_as_frame` |
| `mjs_asActuator` | `MuJoCo.mjs_as_actuator` |
| `mjs_asSensor` | `MuJoCo.mjs_as_sensor` |
| `mjs_asFlex` | `MuJoCo.mjs_as_flex` |
| `mjs_asPair` | `MuJoCo.mjs_as_pair` |
| `mjs_asEquality` | `MuJoCo.mjs_as_equality` |
| `mjs_asExclude` | `MuJoCo.mjs_as_exclude` |
| `mjs_asTendon` | `MuJoCo.mjs_as_tendon` |
| `mjs_asNumeric` | `MuJoCo.mjs_as_numeric` |
| `mjs_asText` | `MuJoCo.mjs_as_text` |
| `mjs_asTuple` | `MuJoCo.mjs_as_tuple` |
| `mjs_asKey` | `MuJoCo.mjs_as_key` |
| `mjs_asMesh` | `MuJoCo.mjs_as_mesh` |
| `mjs_asHField` | `MuJoCo.mjs_as_hfield` |
| `mjs_asSkin` | `MuJoCo.mjs_as_skin` |
| `mjs_asTexture` | `MuJoCo.mjs_as_texture` |
| `mjs_asMaterial` | `MuJoCo.mjs_as_material` |
| `mjs_asPlugin` | `MuJoCo.mjs_as_plugin` |

## Wersja 0.5.0

### Plugins

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjp_defaultPlugin` | `MuJoCo.mjp_default_plugin` |
| `mjp_registerPlugin` | `MuJoCo.mjp_register_plugin` |
| `mjp_pluginCount` | `MuJoCo.mjp_plugin_count` |
| `mjp_getPlugin` | `MuJoCo.mjp_get_plugin` |
| `mjp_getPluginAtSlot` | `MuJoCo.mjp_get_plugin_at_slot` |
| `mjp_defaultProvider` | `MuJoCo.mjp_default_provider` |
| `mjp_registerProvider` | `MuJoCo.mjp_register_provider` |
| `mjp_providerCount` | `MuJoCo.mjp_provider_count` |
| `mjp_findProvider` | `MuJoCo.mjp_find_provider` |
| `mjp_getProviderAtSlot` | `MuJoCo.mjp_get_provider_at_slot` |
| `mjp_registerDecoder` | `MuJoCo.mjp_register_decoder` |
| `mjp_defaultDecoder` | `MuJoCo.mjp_default_decoder` |
| `mjp_findDecoder` | `MuJoCo.mjp_find_decoder` |
| `mjp_registerEncoder` | `MuJoCo.mjp_register_encoder` |
| `mjp_defaultEncoder` | `MuJoCo.mjp_default_encoder` |
| `mjp_findEncoder` | `MuJoCo.mjp_find_encoder` |
| `mjp_registerArchiveProvider` | `MuJoCo.mjp_register_archive_provider` |
| `mjp_findArchiveProvider` | `MuJoCo.mjp_find_archive_provider` |
| `mjp_archiveProviderCount` | `MuJoCo.mjp_archive_provider_count` |

### Resources

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_openResource` | `MuJoCo.mju_open_resource` |
| `mju_closeResource` | `MuJoCo.mju_close_resource` |
| `mju_readResource` | `MuJoCo.mju_read_resource` |
| `mju_writeResource` | `MuJoCo.mju_write_resource` |
| `mju_getResourceDir` | `MuJoCo.mju_get_resource_dir` |
| `mju_isModifiedResource` | `MuJoCo.mju_is_modified_resource` |
| `mju_decodeResource` | `MuJoCo.mju_decode_resource` |

### Threads

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_threadpool` | `MuJoCo.mju_threadpool` |

### Batched simulation

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjb_defaultConfig` | `MuJoCo.mjb_default_config` |
| `mjb_makeBatch` | `MuJoCo.mjb_make_batch` |
| `mjb_deleteBatch` | `MuJoCo.mjb_delete_batch` |
| `mjb_nstate` | `MuJoCo.mjb_nstate` |
| `mjb_state` | `MuJoCo.mjb_state` |
| `mjb_stateComponent` | `MuJoCo.mjb_state_component` |
| `mjb_warning` | `MuJoCo.mjb_warning` |
| `mjb_step` | `MuJoCo.mjb_step` |
| `mjb_forward` | `MuJoCo.mjb_forward` |
| `mjb_reset` | `MuJoCo.mjb_reset` |
| `mjb_status` | `MuJoCo.mjb_status` |
| `mjb_error` | `MuJoCo.mjb_error` |
| `mjb_output` | `MuJoCo.mjb_output` |
| `mjb_expand` | `MuJoCo.mjb_expand` |
| `mjb_expanded` | `MuJoCo.mjb_expanded` |
| `mjb_setConst` | `MuJoCo.mjb_set_const` |
| `mjb_setModels` | `MuJoCo.mjb_set_models` |
| `mjb_rollout` | `MuJoCo.mjb_rollout` |
| `mjb_apply` | `MuJoCo.mjb_apply` |
| `mjb_getModel` | `MuJoCo.mjb_get_model` |
| `mjb_getData` | `MuJoCo.mjb_get_data` |
| `mjb_nsim` | `MuJoCo.mjb_nsim` |
| `mjb_nthread` | `MuJoCo.mjb_nthread` |
| `mjb_persistent` | `MuJoCo.mjb_persistent` |
| `mjb_model` | `MuJoCo.mjb_model` |

## Wersja 0.6.0

### Interaction

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjv_defaultCamera` | `MuJoCo.mjv_default_camera` |
| `mjv_defaultFreeCamera` | `MuJoCo.mjv_default_free_camera` |
| `mjv_defaultPerturb` | `MuJoCo.mjv_default_perturb` |
| `mjv_room2model` | `MuJoCo.mjv_room2model` |
| `mjv_model2room` | `MuJoCo.mjv_model2room` |
| `mjv_cameraInModel` | `MuJoCo.mjv_camera_in_model` |
| `mjv_cameraInRoom` | `MuJoCo.mjv_camera_in_room` |
| `mjv_frustumHeight` | `MuJoCo.mjv_frustum_height` |
| `mjv_alignToCamera` | `MuJoCo.mjv_align_to_camera` |
| `mjv_moveCamera` | `MuJoCo.mjv_move_camera` |
| `mjv_movePerturb` | `MuJoCo.mjv_move_perturb` |
| `mjv_moveModel` | `MuJoCo.mjv_move_model` |
| `mjv_initPerturb` | `MuJoCo.mjv_init_perturb` |
| `mjv_applyPerturbPose` | `MuJoCo.mjv_apply_perturb_pose` |
| `mjv_applyPerturbForce` | `MuJoCo.mjv_apply_perturb_force` |
| `mjv_averageCamera` | `MuJoCo.mjv_average_camera` |
| `mjv_camera2GLCamera` | `MuJoCo.mjv_camera2gl_camera` |
| `mjv_select` | `MuJoCo.mjv_select` |

### Visualization

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjv_defaultOption` | `MuJoCo.mjv_default_option` |
| `mjv_defaultFigure` | `MuJoCo.mjv_default_figure` |
| `mjv_initGeom` | `MuJoCo.mjv_init_geom` |
| `mjv_connector` | `MuJoCo.mjv_connector` |
| `mjv_defaultScene` | `MuJoCo.mjv_default_scene` |
| `mjv_makeScene` | `MuJoCo.mjv_make_scene` |
| `mjv_freeScene` | `MuJoCo.mjv_free_scene` |
| `mjv_updateScene` | `MuJoCo.mjv_update_scene` |
| `mjv_copyModel` | `MuJoCo.mjv_copy_model` |
| `mjv_addGeoms` | `MuJoCo.mjv_add_geoms` |
| `mjv_makeLights` | `MuJoCo.mjv_make_lights` |
| `mjv_updateCamera` | `MuJoCo.mjv_update_camera` |
| `mjv_updateSkin` | `MuJoCo.mjv_update_skin` |
| `mjv_cameraFrame` | `MuJoCo.mjv_camera_frame` |
| `mjv_cameraFrustum` | `MuJoCo.mjv_camera_frustum` |

## Wersja 0.7.0

### OpenGL rendering

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjr_defaultContext` | `MuJoCo.mjr_default_context` |
| `mjr_defaultRendererInfo` | `MuJoCo.mjr_default_renderer_info` |
| `mjr_getRendererInfo` | `MuJoCo.mjr_get_renderer_info` |
| `mjr_makeContext` | `MuJoCo.mjr_make_context` |
| `mjr_changeFont` | `MuJoCo.mjr_change_font` |
| `mjr_addAux` | `MuJoCo.mjr_add_aux` |
| `mjr_freeContext` | `MuJoCo.mjr_free_context` |
| `mjr_resizeOffscreen` | `MuJoCo.mjr_resize_offscreen` |
| `mjr_uploadTexture` | `MuJoCo.mjr_upload_texture` |
| `mjr_uploadMesh` | `MuJoCo.mjr_upload_mesh` |
| `mjr_uploadHField` | `MuJoCo.mjr_upload_hfield` |
| `mjr_restoreBuffer` | `MuJoCo.mjr_restore_buffer` |
| `mjr_setBuffer` | `MuJoCo.mjr_set_buffer` |
| `mjr_readPixels` | `MuJoCo.mjr_read_pixels` |
| `mjr_drawPixels` | `MuJoCo.mjr_draw_pixels` |
| `mjr_blitBuffer` | `MuJoCo.mjr_blit_buffer` |
| `mjr_setAux` | `MuJoCo.mjr_set_aux` |
| `mjr_blitAux` | `MuJoCo.mjr_blit_aux` |
| `mjr_text` | `MuJoCo.mjr_text` |
| `mjr_overlay` | `MuJoCo.mjr_overlay` |
| `mjr_maxViewport` | `MuJoCo.mjr_max_viewport` |
| `mjr_rectangle` | `MuJoCo.mjr_rectangle` |
| `mjr_label` | `MuJoCo.mjr_label` |
| `mjr_figure` | `MuJoCo.mjr_figure` |
| `mjr_render` | `MuJoCo.mjr_render` |
| `mjr_finish` | `MuJoCo.mjr_finish` |
| `mjr_getError` | `MuJoCo.mjr_get_error` |
| `mjr_findRect` | `MuJoCo.mjr_find_rect` |

### UI framework

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjui_themeSpacing` | `MuJoCo.mjui_theme_spacing` |
| `mjui_themeColor` | `MuJoCo.mjui_theme_color` |
| `mjui_add` | `MuJoCo.mjui_add` |
| `mjui_addToSection` | `MuJoCo.mjui_add_to_section` |
| `mjui_resize` | `MuJoCo.mjui_resize` |
| `mjui_update` | `MuJoCo.mjui_update` |
| `mjui_event` | `MuJoCo.mjui_event` |
| `mjui_render` | `MuJoCo.mjui_render` |

## Wersja 0.8.0

### Filament rendering

| Funkcja MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mjrf_defaultContextConfig` | `MuJoCo.mjrf_default_context_config` |
| `mjrf_createContext` | `MuJoCo.mjrf_create_context` |
| `mjrf_destroyContext` | `MuJoCo.mjrf_destroy_context` |
| `mjrf_getRendererInfo` | `MuJoCo.mjrf_get_renderer_info` |
| `mjrf_defaultShadowOpts` | `MuJoCo.mjrf_default_shadow_opts` |
| `mjrf_defaultMaterialOpts` | `MuJoCo.mjrf_default_material_opts` |
| `mjrf_defaultHeadlightOpts` | `MuJoCo.mjrf_default_headlight_opts` |
| `mjrf_defaultSkyboxOpts` | `MuJoCo.mjrf_default_skybox_opts` |
| `mjrf_defaultHazeOpts` | `MuJoCo.mjrf_default_haze_opts` |
| `mjrf_defaultFogOpts` | `MuJoCo.mjrf_default_fog_opts` |
| `mjrf_defaultBloomOpts` | `MuJoCo.mjrf_default_bloom_opts` |
| `mjrf_defaultVignetteOpts` | `MuJoCo.mjrf_default_vignette_opts` |
| `mjrf_defaultReflectionOpts` | `MuJoCo.mjrf_default_reflection_opts` |
| `mjrf_defaultDepthOfFieldOpts` | `MuJoCo.mjrf_default_depth_of_field_opts` |
| `mjrf_defaultDitheringOpts` | `MuJoCo.mjrf_default_dithering_opts` |
| `mjrf_defaultColorGradingOpts` | `MuJoCo.mjrf_default_color_grading_opts` |
| `mjrf_defaultAntialiasingOpts` | `MuJoCo.mjrf_default_antialiasing_opts` |
| `mjrf_defaultAmbientOcclusionOpts` | `MuJoCo.mjrf_default_ambient_occlusion_opts` |
| `mjrf_defaultRenderOpts` | `MuJoCo.mjrf_default_render_opts` |
| `mjrf_modelRenderOpts` | `MuJoCo.mjrf_model_render_opts` |
| `mjrf_defaultRenderRequest` | `MuJoCo.mjrf_default_render_request` |
| `mjrf_defaultReadRequest` | `MuJoCo.mjrf_default_read_request` |
| `mjrf_render` | `MuJoCo.mjrf_render` |
| `mjrf_waitForFrame` | `MuJoCo.mjrf_wait_for_frame` |
| `mjrf_flush` | `MuJoCo.mjrf_flush` |
| `mjrf_setClearColor` | `MuJoCo.mjrf_set_clear_color` |
| `mjrf_defaultFrameStats` | `MuJoCo.mjrf_default_frame_stats` |
| `mjrf_getFrameStats` | `MuJoCo.mjrf_get_frame_stats` |
| `mjrf_defaultTextureConfig` | `MuJoCo.mjrf_default_texture_config` |
| `mjrf_createTexture` | `MuJoCo.mjrf_create_texture` |
| `mjrf_destroyTexture` | `MuJoCo.mjrf_destroy_texture` |
| `mjrf_defaultTextureData` | `MuJoCo.mjrf_default_texture_data` |
| `mjrf_uploadTexture` | `MuJoCo.mjrf_upload_texture` |
| `mjrf_getTextureWidth` | `MuJoCo.mjrf_get_texture_width` |
| `mjrf_getTextureHeight` | `MuJoCo.mjrf_get_texture_height` |
| `mjrf_getTextureSamplerType` | `MuJoCo.mjrf_get_texture_sampler_type` |
| `mjrf_defaultMeshConfig` | `MuJoCo.mjrf_default_mesh_config` |
| `mjrf_createMesh` | `MuJoCo.mjrf_create_mesh` |
| `mjrf_destroyMesh` | `MuJoCo.mjrf_destroy_mesh` |
| `mjrf_defaultMeshData` | `MuJoCo.mjrf_default_mesh_data` |
| `mjrf_uploadMesh` | `MuJoCo.mjrf_upload_mesh` |
| `mjrf_defaultSceneParams` | `MuJoCo.mjrf_default_scene_params` |
| `mjrf_createScene` | `MuJoCo.mjrf_create_scene` |
| `mjrf_destroyScene` | `MuJoCo.mjrf_destroy_scene` |
| `mjrf_addSceneLight` | `MuJoCo.mjrf_add_scene_light` |
| `mjrf_removeSceneLight` | `MuJoCo.mjrf_remove_scene_light` |
| `mjrf_addSceneRenderable` | `MuJoCo.mjrf_add_scene_renderable` |
| `mjrf_removeSceneRenderable` | `MuJoCo.mjrf_remove_scene_renderable` |
| `mjrf_setSceneSkybox` | `MuJoCo.mjrf_set_scene_skybox` |
| `mjrf_configureSceneFromModel` | `MuJoCo.mjrf_configure_scene_from_model` |
| `mjrf_setSceneMsaa` | `MuJoCo.mjrf_set_scene_msaa` |
| `mjrf_defaultLightParams` | `MuJoCo.mjrf_default_light_params` |
| `mjrf_createLight` | `MuJoCo.mjrf_create_light` |
| `mjrf_destroyLight` | `MuJoCo.mjrf_destroy_light` |
| `mjrf_setLightActive` | `MuJoCo.mjrf_set_light_active` |
| `mjrf_setLightCastShadow` | `MuJoCo.mjrf_set_light_cast_shadow` |
| `mjrf_setLightColor` | `MuJoCo.mjrf_set_light_color` |
| `mjrf_setLightIntensity` | `MuJoCo.mjrf_set_light_intensity` |
| `mjrf_setLightRange` | `MuJoCo.mjrf_set_light_range` |
| `mjrf_setLightCutoff` | `MuJoCo.mjrf_set_light_cutoff` |
| `mjrf_setLightSoftness` | `MuJoCo.mjrf_set_light_softness` |
| `mjrf_setLightBulbRadius` | `MuJoCo.mjrf_set_light_bulb_radius` |
| `mjrf_setLightShadowMapSize` | `MuJoCo.mjrf_set_light_shadow_map_size` |
| `mjrf_setLightPose` | `MuJoCo.mjrf_set_light_pose` |
| `mjrf_getLightType` | `MuJoCo.mjrf_get_light_type` |
| `mjrf_defaultMaterial` | `MuJoCo.mjrf_default_material` |
| `mjrf_defaultRenderableParams` | `MuJoCo.mjrf_default_renderable_params` |
| `mjrf_createRenderable` | `MuJoCo.mjrf_create_renderable` |
| `mjrf_destroyRenderable` | `MuJoCo.mjrf_destroy_renderable` |
| `mjrf_setRenderableMesh` | `MuJoCo.mjrf_set_renderable_mesh` |
| `mjrf_setRenderableGeomMesh` | `MuJoCo.mjrf_set_renderable_geom_mesh` |
| `mjrf_setRenderableMaterial` | `MuJoCo.mjrf_set_renderable_material` |
| `mjrf_getRenderableMaterial` | `MuJoCo.mjrf_get_renderable_material` |
| `mjrf_setRenderablePose` | `MuJoCo.mjrf_set_renderable_pose` |
| `mjrf_setRenderableSize` | `MuJoCo.mjrf_set_renderable_size` |
| `mjrf_setRenderableCastShadow` | `MuJoCo.mjrf_set_renderable_cast_shadow` |
| `mjrf_defaultRenderTargetConfig` | `MuJoCo.mjrf_default_render_target_config` |
| `mjrf_createRenderTarget` | `MuJoCo.mjrf_create_render_target` |
| `mjrf_destroyRenderTarget` | `MuJoCo.mjrf_destroy_render_target` |
| `mjrf_resizeRenderTarget` | `MuJoCo.mjrf_resize_render_target` |

## Wersja 0.9.0

### Zmienne globalne (nie są funkcjami)

| Zmienna MuJoCo C API | Metoda w gemie Ruby |
|---|---|
| `mju_user_malloc` | `MuJoCo.mju_user_malloc` |
| `mju_user_free` | `MuJoCo.mju_user_free` |
| `mju_user_error` | `MuJoCo.mju_user_error` |
| `mju_user_warning` | `MuJoCo.mju_user_warning` |
| `mjcb_passive` | `MuJoCo.mjcb_passive` |
| `mjcb_control` | `MuJoCo.mjcb_control` |
| `mjcb_contactfilter` | `MuJoCo.mjcb_contactfilter` |
| `mjcb_sensor` | `MuJoCo.mjcb_sensor` |
| `mjcb_time` | `MuJoCo.mjcb_time` |
| `mjcb_act_dyn` | `MuJoCo.mjcb_act_dyn` |
| `mjcb_act_gain` | `MuJoCo.mjcb_act_gain` |
| `mjcb_act_bias` | `MuJoCo.mjcb_act_bias` |
| `mjCOLLISIONFUNC` | `MuJoCo.mjcollisionfunc` |
| `mjDISABLESTRING` | `MuJoCo.mjdisablestring` |
| `mjENABLESTRING` | `MuJoCo.mjenablestring` |
| `mjTIMERSTRING` | `MuJoCo.mjtimerstring` |
| `mjLABELSTRING` | `MuJoCo.mjlabelstring` |
| `mjFRAMESTRING` | `MuJoCo.mjframestring` |
| `mjVISSTRING` | `MuJoCo.mjvisstring` |
| `mjRNDSTRING` | `MuJoCo.mjrndstring` |
| `mjTOPICSTRING` | `MuJoCo.mjtopicstring` |
