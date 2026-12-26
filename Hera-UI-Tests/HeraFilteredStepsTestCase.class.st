Class {
	#name : 'HeraFilteredStepsTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-UI-Tests-Step Browser',
	#package : 'Hera-UI-Tests',
	#tag : 'Step Browser'
}

{ #category : 'running' }
HeraFilteredStepsTestCase >> describedClass [

	^ HeraFilteredSteps
]

{ #category : 'tests' }
HeraFilteredStepsTestCase >> testFilteredStepsAreSortedCaseInsensitively [

	subject
		scope: (HeraScope new addClass: PharoFinderAcceptanceTest);
		stepFilterCriteria: HeraStepFilterCriteria new;
		filterSteps.
	self
		assert: (subject filteredSteps collect: [ :each | each fullStepDescription ])
		equals: {
			'Given the Finder is open' .
			'Given the search mode is {string}' .
			'Then I see exactly the following items in the {string} list:' .
			'Then I see the following matching methods:' .
			'Then I see the following selected items in the {string} list:' .
			'Then I see the following text in the {string} field:' .
			'Then I see the following {string} tree:' .
			'Then I see {string} in the {string} field' .
			'Then the stopwatch shows less than {duration}' .
			'Then the title of the window identified by {string} is {string}' .
			'Then the title of the window is {string}' .
			'Then the window identified by {string} closes' .
			'Then the {string} button is disabled' .
			'Then the {string} button is enabled' .
			'Then the {string} checkbox is checked' .
			'Then the {string} checkbox is unchecked' .
			'Then the {string} list is empty' .
			'Then the {string} radio button is off' .
			'Then the {string} radio button is on' .
			'Then the {string} tree is empty' .
			'Then the {string} window closes' .
			'Then the {string} window opens' .
			'Then the {string} window opens, identified by {string}' .
			'Then {string} is collapsed in the {string} tree' .
			'Then {string} is expanded in the {string} tree' .
			'Then {string} is not selected in the {string} tree' .
			'Then {string} is selected in the {string} tree' .
			'When I activate the window identified by {string}' .
			'When I activate the {string} window' .
			'When I check "Case"' .
			'When I check "Exact"' .
			'When I check the {string} checkbox' .
			'When I click the close box of the window identified by {string}' .
			'When I click the close box of the {string} window' .
			'When I collapse {string} in the {string} tree' .
			'When I debug' .
			'When I double click {string} in the {string} tree' .
			'When I expand {string} in the {string} tree' .
			'When I fill in {string} in the {string} field' .
			'When I press the {string} button' .
			'When I search for {string}' .
			'When I search in {word} for {string}' .
			'When I select item {int} in the {string} list' .
			'When I select items {} in the {string} list' .
			'When I select the {string} menu item from the Pharo menu bar' .
			'When I select the {string} radio button' .
			'When I select {string} in the {string} tree' .
			'When I start the stopwatch' .
			'When I stop the stopwatch' .
			'When I uncheck "Substring"' .
			'When I uncheck the {string} checkbox' } asOrderedCollection
]

{ #category : 'tests' }
HeraFilteredStepsTestCase >> testOnlyUnusedSteps [
	"The used steps are determined when the filter is turned on, not each time the steps are filtered."

	| class criteria sleepSelectors |
	class := HeraAcceptanceTest newAnonymousSubclass.
	class compile: 'stepISleep <heraStepDefinition: #(#When ''I sleep'')>'.
	criteria := HeraStepFilterCriteria new.
	criteria query: 'I sleep'.
	subject
		scope: (HeraScope new addClass: class; yourself);
		stepFilterCriteria: criteria;
		filterSteps.
	sleepSelectors := [ (subject filteredSteps collect: [ :each | each stepSelector ]) asArray ].
	self assert: sleepSelectors value equals: #( #stepISleep ).
	criteria onlyUnusedSteps: true.
	self assert: sleepSelectors value equals: #( #stepISleep ).

	class compile: 'featureSleeping
		<heraFeature: ''Sleeping''>
		^ (self feature: ''Sleeping'') scenarios: { (self scenario: ''At night'') when: ''I sleep'' }'.
	criteria query: 'sleep'.
	self assert: sleepSelectors value equals: #( #stepISleep ).
	criteria onlyUnusedSteps: false.
	self assert: sleepSelectors value equals: #( #stepISleep ).
	criteria onlyUnusedSteps: true.
	self assert: sleepSelectors value equals: #()
]
