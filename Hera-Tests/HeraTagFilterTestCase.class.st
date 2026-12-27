Class {
	#name : 'HeraTagFilterTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Running',
	#package : 'Hera-Tests',
	#tag : 'Running'
}

{ #category : 'running' }
HeraTagFilterTestCase >> describedClass [

	^ HeraTagFilter
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testInvalidTagExpression [

	self should: [ subject tagExpression: '@smoke and' ] raise: HeraTagExpressionError
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testRejectsScenarioWithoutMatchingTag [

	| scenario |
	subject tagExpression: '@smoke'.
	scenario := HeraScenario new tags: #(#regression).
	self deny: (subject selects: scenario)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testRejectsScenarioWithoutTags [

	| scenario |
	subject tagExpression: '@smoke'.
	scenario := HeraScenario new tags: #().
	self deny: (subject selects: scenario)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testScenarioOutlineWithoutExamples [
	"Without examples, the scenario outline itself is filtered, because there are no scenarios for the examples."

	| scenarioOutline |
	scenarioOutline := HeraScenarioOutline new
		tags: #( #smoke );
		inheritedTags: #( #slow );
		yourself.
	subject tagExpression: '@smoke and @slow'.
	self assert: (subject selects: scenarioOutline).
	subject tagExpression: 'not @smoke'.
	self deny: (subject selects: scenarioOutline)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testSelectsFeature [

	self assert: (subject selects: HeraFeature new)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testSelectsRule [

	self assert: (subject selects: HeraRule new)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testSelectsScenarioWithMatchingTag [

	| scenario |
	subject tagExpression: '@smoke'.
	scenario := HeraScenario new tags: {#smoke}.
	self assert: (subject selects: scenario)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testSelectsScenarioWithMultipleTags [

	| scenario |
	subject tagExpression: '@smoke'.
	scenario := HeraScenario new tags: #(#regression #smoke).
	self assert: (subject selects: scenario)
]

{ #category : 'tests' }
HeraTagFilterTestCase >> testTagExpressionIncludesInheritedTags [

	| scenario |
	scenario := HeraScenario new
		tags: #( #smoke );
		inheritedTags: #( #slow );
		yourself.
	subject tagExpression: '@smoke and @slow'.
	self assert: (subject selects: scenario).
	subject tagExpression: '@smoke and not @slow'.
	self deny: (subject selects: scenario)
]
