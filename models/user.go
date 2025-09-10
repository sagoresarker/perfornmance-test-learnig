package models

import (
	"time"

	"gorm.io/gorm"
)

// User represents a user in the system
type User struct {
	ID        uint           `json:"id" gorm:"primaryKey"`
	Name      string         `json:"name" gorm:"not null"`
	Email     string         `json:"email" gorm:"uniqueIndex;not null"`
	Age       int            `json:"age"`
	Phone     string         `json:"phone,omitempty" gorm:"size:20"`
	Status    string         `json:"status,omitempty" gorm:"size:20;default:active"`
	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `json:"deleted_at" gorm:"index"`
}

// CreateUserRequest represents the request payload for creating a user
type CreateUserRequest struct {
	Name   string `json:"name" binding:"required"`
	Email  string `json:"email" binding:"required,email"`
	Age    int    `json:"age" binding:"min=0,max=120"`
	Phone  string `json:"phone,omitempty" binding:"omitempty,len=10|len=11"`
	Status string `json:"status,omitempty" binding:"omitempty,oneof=active inactive suspended"`
}

// UpdateUserRequest represents the request payload for updating a user
type UpdateUserRequest struct {
	Name   *string `json:"name,omitempty"`
	Email  *string `json:"email,omitempty" binding:"omitempty,email"`
	Age    *int    `json:"age,omitempty" binding:"omitempty,min=0,max=120"`
	Phone  *string `json:"phone,omitempty" binding:"omitempty,len=10|len=11"`
	Status *string `json:"status,omitempty" binding:"omitempty,oneof=active inactive suspended"`
}
