Class {
	#name : 'HeraCommentStepTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Script elements',
	#package : 'Hera-Tests',
	#tag : 'Script elements'
}

{ #category : 'accessing' }
HeraCommentStepTestCase >> describedClass [

	^ HeraCommentStep
]

{ #category : 'tests' }
HeraCommentStepTestCase >> testEquality [

	subject text: 'A comment'.
	self assert: subject equals: (HeraCommentStep new text: 'A comment').
	self deny: subject equals: (HeraCommentStep new text: 'Another comment')
]

{ #category : 'tests' }
HeraCommentStepTestCase >> testPrintString [

	subject text: 'A comment'.
	self assert: subject printString equals: '# A comment'
]
