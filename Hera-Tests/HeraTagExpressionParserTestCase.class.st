Class {
	#name : 'HeraTagExpressionParserTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Running',
	#package : 'Hera-Tests',
	#tag : 'Running'
}

{ #category : 'asserting' }
HeraTagExpressionParserTestCase >> assert: aTagExpression selects: selectedTagSets rejects: rejectedTagSets [

	| predicate |
	predicate := subject parse: aTagExpression.
	selectedTagSets do: [ :tags |
		self assert: (predicate value: tags) description: [ '{1} should select {2}' format: { aTagExpression . tags } ] ].
	rejectedTagSets do: [ :tags |
		self deny: (predicate value: tags) description: [ '{1} should reject {2}' format: { aTagExpression . tags } ] ]
]

{ #category : 'asserting' }
HeraTagExpressionParserTestCase >> assertParsing: aTagExpression signalsErrorWithText: aString [

	self
		should: [ subject parse: aTagExpression ]
		raise: HeraTagExpressionError
		withExceptionDo: [ :error | self assert: error messageText equals: aString ]
]

{ #category : 'running' }
HeraTagExpressionParserTestCase >> describedClass [

	^ HeraTagExpressionParser
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testAnd [

	self assert: '@a and @b and @c' selects: #( #(a b c) ) rejects: #( #() #(a) #(a b) #(b c) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testAndBindsTighterThanOr [

	self assert: '@a or @b and @c' selects: #( #(a) #(b c) ) rejects: #( #(b) #(c) ).
	self assert: '@a and @b or @c' selects: #( #(a b) #(c) ) rejects: #( #(a) #(b) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testDoubleNot [

	self assert: 'not not @a' selects: #( #(a) ) rejects: #( #() #(b) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testKeywordsCanBeTags [

	self assert: '@and and not @or' selects: #( #(and) ) rejects: #( #() #(and or) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testMissingOperator [

	self assertParsing: '@a @b' signalsErrorWithText: '"and" or "or" is expected instead of "@b".'.
	self assertParsing: '@a not @b' signalsErrorWithText: '"and" or "or" is expected instead of "not".'
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testMissingTag [

	self assertParsing: '' signalsErrorWithText: 'A tag is expected at the end of the tag expression.'.
	self assertParsing: '@a and' signalsErrorWithText: 'A tag is expected at the end of the tag expression.'.
	self assertParsing: 'not' signalsErrorWithText: 'A tag is expected at the end of the tag expression.'.
	self assertParsing: '@a or or @b' signalsErrorWithText: 'A tag that starts with @ is expected instead of "or".'.
	self assertParsing: '()' signalsErrorWithText: 'A tag that starts with @ is expected instead of ")".'
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testNot [

	self assert: 'not @a' selects: #( #() #(b) ) rejects: #( #(a) #(a b) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testNotBindsTighterThanAnd [

	self assert: 'not @a and @b' selects: #( #(b) ) rejects: #( #() #(a) #(a b) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testOr [

	self assert: '@a or @b or @c' selects: #( #(a) #(b) #(c) #(a b) ) rejects: #( #() #(d) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testParentheses [

	self assert: '(@a or @b) and @c' selects: #( #(a c) #(b c) ) rejects: #( #(a) #(c) #(a b) ).
	self assert: 'not (@a or @b)' selects: #( #() #(c) ) rejects: #( #(a) #(b) ).
	self assert: '((@a))' selects: #( #(a) ) rejects: #( #(b) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testTag [

	self assert: '@a' selects: #( #(a) #(a b) ) rejects: #( #() #(b) #(ab) )
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testTagWithoutAtSign [

	self assertParsing: 'slow' signalsErrorWithText: 'A tag that starts with @ is expected instead of "slow".'.
	self assertParsing: '@' signalsErrorWithText: 'A tag that starts with @ is expected instead of "@".'
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testUnbalancedParentheses [

	self assertParsing: '(@a or @b' signalsErrorWithText: 'A closing parenthesis is missing.'.
	self assertParsing: '@a)' signalsErrorWithText: '"and" or "or" is expected instead of ")".'
]

{ #category : 'tests' }
HeraTagExpressionParserTestCase >> testWhitespaceIsNotSignificant [

	self assert: '  ( @a   or @b )and @c ' selects: #( #(a c) #(b c) ) rejects: #( #(a) #(c) )
]
