Class {
	#name : 'HeraAcceptanceTestWithCommentsForTesting',
	#superclass : 'HeraAcceptanceTestForTesting',
	#category : 'Hera-AcceptanceTestsForTesting',
	#package : 'Hera-AcceptanceTestsForTesting'
}

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithComments [

	<heraFeature: 'With comments'>

	^ (self feature: 'With comments')
		scenarios: {
			(self scenario: 'Commented scenario')
				comment: 'First comment';
				given: 'I am ready';
				comment: 'I pause';
				then: 'I am done';
				comment: 'Last comment' }
]

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithCommentsInBackground [

	<heraFeature: 'With comments in background'>

	^ (self feature: 'With comments in background')
		background: (self background
			comment: 'First comment';
			given: 'I am ready';
			comment: 'I pause');
		scenarios: {
			(self scenario: 'Scenario after background')
				then: 'I am done' }
]

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithCommentsInData [

	<heraFeature: 'With comments in data'>

	^ (self feature: 'With comments in data')
		scenarios: {
			(self scenario: 'Commented data')
				given: 'a table' with: (self dataTable: {
					(self dataComment: 'First comment, longer than the rows') .
					{ 'name' } .
					(self dataComment: 'Second comment') .
					{ 'Ann' } });
				and: 'a tree' with: (self dataTree: {
					(self dataComment: 'Third comment') .
					'Ann' -> {
						(self dataComment: 'Fourth comment') .
						'Bob' -> { } } });
				comment: 'Last comment' }
]

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithOnlyComments [

	<heraFeature: 'With only comments'>

	^ (self feature: 'With only comments')
		scenarios: {
			(self scenario: 'Scenario without steps')
				comment: 'Given I am ready' }
]

{ #category : 'steps' }
HeraAcceptanceTestWithCommentsForTesting >> stepATable: aDataTable [

	<heraStepDefinition: #(Given 'a table')>

	self assert: aDataTable rows equals: { { 'name' } . { 'Ann' } }
]

{ #category : 'steps' }
HeraAcceptanceTestWithCommentsForTesting >> stepATree: aDataTree [

	<heraStepDefinition: #(And 'a tree')>

	self assert: aDataTree data size equals: 2
]

{ #category : 'steps' }
HeraAcceptanceTestWithCommentsForTesting >> stepIAmDone [

	<heraStepDefinition: #(Then 'I am done')>
]

{ #category : 'steps' }
HeraAcceptanceTestWithCommentsForTesting >> stepIAmReady [

	<heraStepDefinition: #(Given 'I am ready')>
]
