"
I parse tag expressions, which select scenarios by their tags. For example: @smoke and not (@slow or @manual).

I support the operators of Cucumber tag expressions: `not`, `and`, and `or`. `not` binds tighter than `and`, and `and` binds tighter than `or`. Parentheses override that order.

I do not support the escape character of Cucumber, so a tag with a space or a parenthesis cannot be used in a tag expression.
"
Class {
	#name : 'HeraTagExpressionParser',
	#superclass : 'Object',
	#instVars : [
		'tokens'
	],
	#category : 'Hera-Running',
	#package : 'Hera',
	#tag : 'Running'
}

{ #category : 'parsing' }
HeraTagExpressionParser >> parse: aString [
	"Answer a block that takes a collection of tag names without @, and answers whether the tag expression selects them.
	Signal a HeraTagExpressionError when the tag expression is not valid."

	| predicate |
	tokens := (self tokensIn: aString) readStream.
	predicate := self parseDisjunction.
	tokens atEnd ifFalse: [
		self signalError: ('"and" or "or" is expected instead of "{1}".' format: { tokens next }) ].
	^ predicate
]

{ #category : 'private' }
HeraTagExpressionParser >> parseConjunction [

	| predicates |
	predicates := OrderedCollection with: self parseNegation.
	[ self tryRead: 'and' ] whileTrue: [ predicates add: self parseNegation ].
	^ [ :tags | predicates allSatisfy: [ :each | each value: tags ] ]
]

{ #category : 'private' }
HeraTagExpressionParser >> parseDisjunction [

	| predicates |
	predicates := OrderedCollection with: self parseConjunction.
	[ self tryRead: 'or' ] whileTrue: [ predicates add: self parseConjunction ].
	^ [ :tags | predicates anySatisfy: [ :each | each value: tags ] ]
]

{ #category : 'private' }
HeraTagExpressionParser >> parseNegation [

	| predicate |
	(self tryRead: 'not') ifFalse: [ ^ self parseOperand ].
	predicate := self parseNegation.
	^ [ :tags | (predicate value: tags) not ]
]

{ #category : 'private' }
HeraTagExpressionParser >> parseOperand [

	| predicate |
	(self tryRead: '(') ifFalse: [ ^ self parseTag ].
	predicate := self parseDisjunction.
	(self tryRead: ')') ifFalse: [ self signalError: 'A closing parenthesis is missing.' ].
	^ predicate
]

{ #category : 'private' }
HeraTagExpressionParser >> parseTag [

	| token tag |
	tokens atEnd ifTrue: [ self signalError: 'A tag is expected at the end of the tag expression.' ].
	token := tokens next.
	(token size > 1 and: [ token first = $@ ]) ifFalse: [
		self signalError: ('A tag that starts with @ is expected instead of "{1}".' format: { token }) ].
	tag := token allButFirst.
	^ [ :tags | tags includes: tag ]
]

{ #category : 'private' }
HeraTagExpressionParser >> signalError: aString [

	HeraTagExpressionError signal: aString
]

{ #category : 'private' }
HeraTagExpressionParser >> tokensIn: aString [

	^ ((aString copyReplaceAll: '(' with: ' ( ') copyReplaceAll: ')' with: ' ) ') substrings
]

{ #category : 'private' }
HeraTagExpressionParser >> tryRead: aToken [
	"Answer whether the next token is the given one, and skip it if so."

	tokens peek = aToken ifFalse: [ ^ false ].
	tokens next.
	^ true
]
