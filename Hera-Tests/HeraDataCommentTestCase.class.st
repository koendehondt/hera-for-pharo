Class {
	#name : 'HeraDataCommentTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Core',
	#package : 'Hera-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
HeraDataCommentTestCase >> describedClass [

	^ HeraDataComment
]

{ #category : 'tests' }
HeraDataCommentTestCase >> testEquality [

	subject text: 'A comment'.
	self assert: subject equals: (HeraDataComment new text: 'A comment').
	self assert: subject hash equals: (HeraDataComment new text: 'A comment') hash.
	self deny: subject equals: (HeraDataComment new text: 'Another comment')
]

{ #category : 'tests' }
HeraDataCommentTestCase >> testIsHeraDataComment [

	self assert: subject isHeraDataComment.
	self deny: { 'a' } isHeraDataComment.
	self deny: HeraDataTreeItem new isHeraDataComment
]

{ #category : 'tests' }
HeraDataCommentTestCase >> testPrintOn [

	subject text: 'A comment'.
	self assert: subject printString equals: '# A comment'
]
