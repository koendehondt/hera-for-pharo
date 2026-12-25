Class {
	#name : 'HeraCommentAstNode',
	#superclass : 'HeraStepAstNode',
	#instVars : [
		'text'
	],
	#category : 'Hera-AST',
	#package : 'Hera',
	#tag : 'AST'
}

{ #category : 'visiting' }
HeraCommentAstNode >> accept: anAstVisitor [

	^ anAstVisitor visitCommentAstNode: self
]

{ #category : 'testing' }
HeraCommentAstNode >> isCommentNode [

	^ true
]

{ #category : 'testing' }
HeraCommentAstNode >> isStepNode [
	"A comment is part of the steps of a scenario, but it has no step definition."

	^ false
]

{ #category : 'accessing' }
HeraCommentAstNode >> parameters [
	"Text between angle brackets in a comment is not a parameter."

	^ Set new
]

{ #category : 'accessing' }
HeraCommentAstNode >> text [

	^ text
]

{ #category : 'accessing' }
HeraCommentAstNode >> text: aString [

	text := aString
]
