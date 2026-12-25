Class {
	#name : 'HeraCommentAstNodeTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-AST',
	#package : 'Hera-Tests',
	#tag : 'AST'
}

{ #category : 'accessing' }
HeraCommentAstNodeTestCase >> describedClass [

	^ HeraCommentAstNode
]

{ #category : 'tests' }
HeraCommentAstNodeTestCase >> testIsCommentNode [

	self assert: subject isCommentNode.
	self deny: HeraGivenAstNode new isCommentNode
]

{ #category : 'tests' }
HeraCommentAstNodeTestCase >> testIsStepNode [
	"A comment has no step definition to open or to browse."

	self deny: subject isStepNode
]

{ #category : 'tests' }
HeraCommentAstNodeTestCase >> testParameters [

	subject text: 'Buying <fruit>'.
	self assert: subject parameters isEmpty
]
