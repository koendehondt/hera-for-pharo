Class {
	#name : 'HeraLineCommentTogglerTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-UI-Tests-Feature Browser',
	#package : 'Hera-UI-Tests',
	#tag : 'Feature Browser'
}

{ #category : 'running' }
HeraLineCommentTogglerTestCase >> describedClass [

	^ HeraLineCommentToggler
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testAddPrefixAfterIndentation [

	self assert: (self toggle: '	Given a
	When b
	Then c' caretBefore: 'n b') equals: '	Given a
	# Whe|n b
	Then c'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testAddPrefixToEmptyLine [

	subject text: '' selection: (1 to: 0).
	self assert: subject replacement equals: '# '.
	self assert: subject newSelection equals: (3 to: 2)
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testAddPrefixToSelectedLines [
	"The empty line is not commented."

	self
		assert: (self toggle: '	Given a

		| x |
	Then c' selecting: 'n a

		| x')
		equals: '	# Give[n a

		# | x] |
	Then c'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testAddPrefixWhenNotAllSelectedLinesAreComments [

	self
		assert: (self toggle: '	# Given a
	Then c' selecting: '	# Given a
	Then c')
		equals: '[	# # Given a
	# Then c]'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testKeepTextAttributes [

	| text |
	text := 'Given a' asText.
	text makeColor: Color red from: 1 to: 5.
	subject text: text selection: (1 to: 0).
	self assert: subject replacement string equals: '# Given a'.
	self assert: ((subject replacement attributesAt: 3) includes: (TextColor color: Color red))
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testLineAfterSelectedLineEndIsNotIncluded [

	self
		assert: (self toggle: '	Given a
	Then c' selecting: '	Given a
')
		equals: '[	# Given a
]	Then c'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testRemovePrefix [

	self assert: (self toggle: '	Given a
	# When b' caretBefore: 'n b') equals: '	Given a
	Whe|n b'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testRemovePrefixFromSelectedLines [

	self
		assert: (self toggle: '	# Given a

	# Then c' selecting: 'a

	# Then')
		equals: '	Given [a

	Then] c'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testRemovePrefixWithCaretInPrefix [

	self assert: (self toggle: '	# When b' caretBefore: ' When') equals: '	|When b'
]

{ #category : 'tests' }
HeraLineCommentTogglerTestCase >> testRemovePrefixWithoutSpace [

	self assert: (self toggle: '	#When b' caretBefore: 'n b') equals: '	Whe|n b'
]

{ #category : 'helpers' }
HeraLineCommentTogglerTestCase >> toggle: aString caretBefore: aSubstring [

	| position newText |
	position := aString indexOfSubCollection: aSubstring.
	subject text: aString selection: (position to: position - 1).
	newText := (aString copyFrom: 1 to: subject start - 1) , subject replacement , (aString copyFrom: subject end + 1 to: aString size).
	^ (newText copyFrom: 1 to: subject newSelection first - 1) , '|' , (newText copyFrom: subject newSelection first to: newText size)
]

{ #category : 'helpers' }
HeraLineCommentTogglerTestCase >> toggle: aString selecting: selectedString [
	"Answer the text after toggling, with the new selection between square brackets."

	| start newText selection |
	start := aString indexOfSubCollection: selectedString.
	subject text: aString selection: (start to: start + selectedString size - 1).
	newText := (aString copyFrom: 1 to: subject start - 1) , subject replacement , (aString copyFrom: subject end + 1 to: aString size).
	selection := subject newSelection.
	^ (newText copyFrom: 1 to: selection first - 1) , '[' , (newText copyFrom: selection first to: selection last) , ']' , (newText copyFrom: selection last + 1 to: newText size)
]
