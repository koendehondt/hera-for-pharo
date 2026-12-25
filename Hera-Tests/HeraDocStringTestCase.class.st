Class {
	#name : 'HeraDocStringTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Core',
	#package : 'Hera-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
HeraDocStringTestCase >> describedClass [

	^ HeraDocString
]

{ #category : 'private' }
HeraDocStringTestCase >> docStringWithComments [

	^ self describedClass new lines: {
		(HeraDataComment new text: 'First <name>') .
		(HeraDataComment new text: 'Second') .
		'# Not a comment' .
		'Text' }
]

{ #category : 'running' }
HeraDocStringTestCase >> initializeSubject [

	super initializeSubject.
	subject lines: {
		'<users>' .
		'	<user>' .
		'		<name>John</name>' .
		'		<email>john@testing.org</email>' .
		'	</user>' .
		'	<user>' .
		'		<name>Jane</name>' .
		'		<email>jane@testing.org</email>' .
		'	</user>' .
		'</users>' }
]

{ #category : 'tests' }
HeraDocStringTestCase >> testAsStepArgument [

	self assert: subject asStepArgument equals: (HeraDocStringArgument new docString: subject)
]

{ #category : 'tests' }
HeraDocStringTestCase >> testAsString [

	self assert: subject asString equals: '<users>
	<user>
		<name>John</name>
		<email>john@testing.org</email>
	</user>
	<user>
		<name>Jane</name>
		<email>jane@testing.org</email>
	</user>
</users>'
]

{ #category : 'tests' }
HeraDocStringTestCase >> testCommentsAreNotLines [

	| docString |
	docString := self docStringWithComments.
	self assert: docString lines equals: { '# Not a comment' . 'Text' }.
	self assert: docString asString equals: '# Not a comment
Text'.
	self assert: docString elements size equals: 4.
	self deny: docString hasParameters
]

{ #category : 'tests' }
HeraDocStringTestCase >> testCommentsAreNotResolved [

	| docString |
	docString := self docStringWithComments asDocStringWithResolvedParameters: (Dictionary with: 'name' -> 'x').
	self assert: docString elements first text equals: 'First <name>'.
	self assert: docString elements size equals: 4
]

{ #category : 'tests' }
HeraDocStringTestCase >> testEqualityIgnoresComments [

	| docString |
	docString := self describedClass new lines: { '# Not a comment' . 'Text' }.
	self assert: self docStringWithComments equals: docString.
	self assert: self docStringWithComments hash equals: docString hash
]

{ #category : 'tests' }
HeraDocStringTestCase >> testHasParameters [

	subject lines: #().
	self deny: subject hasParameters.
	subject lines: {
		'apples: 3€'.
		'Total: 3€' }.
	self deny: subject hasParameters.
	subject lines: {
		'<product>: <price>'.
		'Total: <total_amount>' }.
	self assert: subject hasParameters.
]

{ #category : 'tests' }
HeraDocStringTestCase >> testParameters [

	subject lines: #().
	self assert: subject parameters equals: Set new.
	subject lines: {
		'apples: 3€'.
		'Total: 3€' }.
	self assert: subject parameters equals: Set new.
	subject lines: {
		'<product>: <price>'.
		'Total: <total_amount>' }.
	self assert: subject parameters equals: (Set with: 'price' with: 'product' with: 'total_amount')
]

{ #category : 'tests' }
HeraDocStringTestCase >> testPrintFormattedOnIndentedWhenEmpty [

	| actualOutput expectedOutput |
	subject lines: #().
	actualOutput := String streamContents: [ :stream | subject printFormattedOn: stream indentation: 2 ].
	expectedOutput := '
		"""
		"""' allButFirst.
	self assert: actualOutput equals: expectedOutput
]

{ #category : 'tests' }
HeraDocStringTestCase >> testPrintFormattedOnIndentedWithIndentation [

	| actualOutput expectedOutput |
	actualOutput := String streamContents: [ :stream | subject printFormattedOn: stream indentation: 2 ].
	expectedOutput := '
		"""
		<users>
			<user>
				<name>John</name>
				<email>john@testing.org</email>
			</user>
			<user>
				<name>Jane</name>
				<email>jane@testing.org</email>
			</user>
		</users>
		"""' allButFirst.
	self assert: actualOutput equals: expectedOutput
]

{ #category : 'tests' }
HeraDocStringTestCase >> testPrintFormattedOnIndentedWithoutIndentation [

	| actualOutput expectedOutput |
	actualOutput := String streamContents: [ :stream | subject printFormattedOn: stream indentation: 0 ].
	expectedOutput := '
"""
<users>
	<user>
		<name>John</name>
		<email>john@testing.org</email>
	</user>
	<user>
		<name>Jane</name>
		<email>jane@testing.org</email>
	</user>
</users>
"""' allButFirst.
	self assert: actualOutput equals: expectedOutput
]

{ #category : 'tests' }
HeraDocStringTestCase >> testPrintOn [

	| actualOutput expectedOutput |
	actualOutput := String streamContents: [ :stream | subject printOn: stream ].
	expectedOutput := '
"""
<users>
	<user>
		<name>John</name>
		<email>john@testing.org</email>
	</user>
	<user>
		<name>Jane</name>
		<email>jane@testing.org</email>
	</user>
</users>
"""' allButFirst.
	self assert: actualOutput equals: expectedOutput
]

{ #category : 'tests' }
HeraDocStringTestCase >> testPrintOnWithComments [

	self assert: self docStringWithComments printString equals: '# First <name>
# Second
"""
# Not a comment
Text
"""'
]
