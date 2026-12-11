Feature: Peer feedback
  Students share work and receive feedback when their instructor releases it.

  Scenario: A student submits work to an open round
    Given a student belongs to a class with an open round
    When the student signs in and submits their work
    Then the submission is saved
    And unreleased feedback is hidden

  Scenario: An instructor assigns reviewers and releases feedback
    Given a class has an instructor and two submitted works
    When the instructor assigns reviewers
    And an assigned student submits feedback
    And the instructor releases the results
    Then the author can read the feedback

  Scenario: A student cannot enter another class through its URL
    Given a student belongs to a class with an open round
    And there is another private class
    When the student signs in and visits the other class directly
    Then access to the other class is denied

  Scenario: An instructor cannot release results before assigning reviewers
    Given a class has an instructor and two submitted works
    When the instructor tries to release the results without assignments
    Then the results remain hidden

  Scenario: A student cannot submit after the deadline
    Given a student belongs to a class with an open round
    And the round deadline has passed
    When the student opens the closed round
    Then the student cannot submit work

  Scenario: A student cannot open another student's assigned review
    Given a class has an instructor and two submitted works
    And a review of Alice's work is assigned to Bob
    When Alice visits that review directly
    Then access to the review is denied
