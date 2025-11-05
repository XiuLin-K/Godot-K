class_name Hurtbox
extends Area2D

@export var effect_spawn_range: Vector2 = Vector2(16, 16)  # 特效生成的最大偏移范围

signal hurt(hitbox, hurtbox, hit_position, hurt_shape_position)
