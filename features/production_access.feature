Feature: Production access
  A production manager can create shows for their production house.
  A manager from another production house cannot open those shows.

  @allow-rescue
  Scenario: A manager creates a production and another manager cannot open it
    Given Aurora Live and Northline Events each have a production manager
    When I sign in as the Aurora Live manager
    And I create "Harbour Lights Live" for Aurora Live
    Then I see the saved production details
    When I sign out and sign in as the Northline Events manager
    And I try to open the saved production
    Then the production is unavailable
