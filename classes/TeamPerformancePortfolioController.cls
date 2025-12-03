/**
 * Controller for Team Performance Portfolio view
 */
public with sharing class TeamPerformancePortfolioController {
  @AuraEnabled(cacheable=false)
  public static List<TeamRepData> getTeamPerformance(Integer dayRange) {
    List<TeamRepData> teamData = new List<TeamRepData>();

    try {
      if (dayRange == null) {
        dayRange = 30;
      }

      Date cutoffDate = PortfolioHealthUtils.getDateRangeFilter(dayRange);
      DateTime cutoffDateTime = DateTime.newInstance(
        cutoffDate.year(),
        cutoffDate.month(),
        cutoffDate.day()
      );

      // Query active users
      List<User> users = [
        SELECT Id, Name, UserRoleId
        FROM User
        WHERE
          IsActive = TRUE
          AND UserRoleId != NULL
          AND (Profile.Name = 'System Administrator'
          OR Profile.Name = 'Standard User')
        LIMIT 100
      ];

      // Collect all user IDs
      Set<Id> userIds = new Set<Id>();
      Map<Id, User> userMap = new Map<Id, User>();
      for (User u : users) {
        userIds.add(u.Id);
        userMap.put(u.Id, u);
      }

      // BULKIFIED: Query all activities grouped by owner (1 query)
      Map<Id, Integer> activityCountMap = new Map<Id, Integer>();
      for (AggregateResult ar : [
        SELECT OwnerId, COUNT(Id) cnt
        FROM Task
        WHERE OwnerId IN :userIds AND CreatedDate >= :cutoffDateTime
        GROUP BY OwnerId
      ]) {
        activityCountMap.put(
          (Id) ar.get('OwnerId'),
          Integer.valueOf(ar.get('cnt'))
        );
      }

      // BULKIFIED: Query all won opportunities grouped by owner (1 query)
      Map<Id, Integer> dealsWonMap = new Map<Id, Integer>();
      Map<Id, Decimal> revenueMap = new Map<Id, Decimal>();
      for (AggregateResult ar : [
        SELECT OwnerId, COUNT(Id) wonCount, SUM(Amount) totalRevenue
        FROM Opportunity
        WHERE
          OwnerId IN :userIds
          AND IsWon = TRUE
          AND CloseDate >= :cutoffDate
        GROUP BY OwnerId
      ]) {
        Id ownerId = (Id) ar.get('OwnerId');
        dealsWonMap.put(
          ownerId,
          ar.get('wonCount') != null
            ? Integer.valueOf(ar.get('wonCount'))
            : 0
        );
        revenueMap.put(
          ownerId,
          ar.get('totalRevenue') != null
            ? (Decimal) ar.get('totalRevenue')
            : 0
        );
      }

      // BULKIFIED: Query all closed opportunities for win rate (1 query)
      Map<Id, Integer> totalClosedMap = new Map<Id, Integer>();
      for (AggregateResult ar : [
        SELECT OwnerId, COUNT(Id) closedCount
        FROM Opportunity
        WHERE
          OwnerId IN :userIds
          AND IsClosed = TRUE
          AND CloseDate >= :cutoffDate
        GROUP BY OwnerId
      ]) {
        totalClosedMap.put(
          (Id) ar.get('OwnerId'),
          Integer.valueOf(ar.get('closedCount'))
        );
      }

      // Process each user with pre-fetched data
      for (User u : users) {
        TeamRepData rep = new TeamRepData();
        rep.userId = u.Id;
        rep.name = u.Name;

        // Get activity count from map
        rep.activityCount = activityCountMap.containsKey(u.Id)
          ? activityCountMap.get(u.Id)
          : 0;

        // Get deals won and revenue from maps
        rep.dealsWon = dealsWonMap.containsKey(u.Id)
          ? dealsWonMap.get(u.Id)
          : 0;
        rep.revenue = revenueMap.containsKey(u.Id)
          ? revenueMap.get(u.Id)
          : 0;

        // Calculate win rate
        Integer totalClosed = totalClosedMap.containsKey(u.Id)
          ? totalClosedMap.get(u.Id)
          : 0;

        if (totalClosed > 0) {
          rep.winRate = (Decimal.valueOf(rep.dealsWon) /
              Decimal.valueOf(totalClosed)) * 100;
        }

        // Calculate performance score
        rep.performanceScore = calculateRepScore(
          rep.activityCount,
          rep.dealsWon,
          rep.revenue
        );
        rep.performanceStatus = getPerformanceStatus(rep.performanceScore);

        teamData.add(rep);
      }

      // Sort by score (highest first)
      teamData.sort(new RepScoreComparator());

      // Return only top 5 performers
      List<TeamRepData> top5 = new List<TeamRepData>();
      for (Integer i = 0; i < Math.min(5, teamData.size()); i++) {
        top5.add(teamData[i]);
      }

      return top5;
    } catch (Exception e) {
      System.debug('Error in getTeamPerformance: ' + e.getMessage());
      throw new AuraHandledException(
        'Unable to load team performance: ' + e.getMessage()
      );
    }
  }

  private static Integer calculateRepScore(
    Integer activityCount,
    Integer dealsWon,
    Decimal revenue
  ) {
    Decimal score = 0; // Start at zero - must earn points

    // Activity score (40 points max)
    if (activityCount > 50) {
      score += 40;
    } else if (activityCount > 25) {
      score += 30;
    } else if (activityCount > 10) {
      score += 20;
    } else if (activityCount > 5) {
      score += 10;
    } else if (activityCount > 0) {
      score += 5;
    }

    // Deals won (30 points max)
    if (dealsWon > 5) {
      score += 30;
    } else if (dealsWon > 2) {
      score += 20;
    } else if (dealsWon > 0) {
      score += 10;
    }

    // Revenue (30 points max)
    if (revenue > 500000) {
      score += 30;
    } else if (revenue > 250000) {
      score += 20;
    } else if (revenue > 100000) {
      score += 15;
    } else if (revenue > 50000) {
      score += 10;
    } else if (revenue > 0) {
      score += 5;
    }

    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return Integer.valueOf(score);
  }

  private static String getPerformanceStatus(Integer score) {
    if (score >= 80)
      return 'Crushing It';
    if (score >= 60)
      return 'On Target';
    if (score >= 40)
      return 'Needs Attention';
    return 'Struggling';
  }

  private class RepScoreComparator implements Comparator<TeamRepData> {
    public Integer compare(TeamRepData r1, TeamRepData r2) {
      // Sort descending (highest scores first)
      if (r1.performanceScore > r2.performanceScore)
        return -1;
      if (r1.performanceScore < r2.performanceScore)
        return 1;
      return 0;
    }
  }
}

