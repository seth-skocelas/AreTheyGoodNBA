//
//  WebService.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 3/10/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import Foundation
import Alamofire
import SVGKit

class WebService {
    
    static let instance = WebService()
    
    let leagueGroup = DispatchGroup()
    let teamGroup = DispatchGroup()
    let playerGroup = DispatchGroup()
    
    let headersNBA: HTTPHeaders = ["Referer": "https://stats.nba.com"]
    let headersWNBA: HTTPHeaders = ["Referer": "https://stats.wnba.com"]
    
    var SELECTED_SEASON = "Season=\(SEASON_YEAR_CURRENT)&"
    var SELECTED_LEAGUE = "LeagueID=00&"
    var currentLeague = LeagueName.NBA
    
    func getBaseURL() -> String {
        if currentLeague == LeagueName.WNBA {
            return WNBA_BASE_URL
        }
        return BASE_URL
    }
    
    func getPictureURL() -> String {
        if currentLeague == LeagueName.WNBA {
            return WNBA_PICTURE_URL
        }
        return BASE_PICTURE_URL
    }
    
    func getHeaders() -> HTTPHeaders {
        if currentLeague == LeagueName.WNBA {
            return headersWNBA
        }
        return headersNBA
    }
    
    func getCommonPlayerInfo(playerID: Int, completed: @escaping (_ commonPlayerInfoDict: Dictionary<String, AnyObject>) -> ()) {
        
        let urlString = "\(getBaseURL())\(PLAYER_INFO)\(SELECTED_LEAGUE)\(PLAYER_ID)\(playerID)"
        //print(urlString)
        let queryURL = URL(string: urlString)!
        
        var commonPlayerInfoDict = Dictionary<String, AnyObject>()
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject>,
               let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>],
               let commonPlayerInfo = resultSets.first {

                let headers = (commonPlayerInfo["headers"] as? [AnyObject]) ?? []
                //print(headers[0])

                let rowSet = (commonPlayerInfo["rowSet"] as? [AnyObject]) ?? []

                if let rowSetValues = rowSet.first as? [AnyObject] {
                    //print(rowSetValues[0])

                    for i in 0 ..< min(headers.count, rowSetValues.count) {
                        if let key = headers[i] as? String {
                            commonPlayerInfoDict.updateValue(rowSetValues[i], forKey: key)
                        }
                    }
                }

                //print(commonPlayerInfoDict)

            }
            
            completed(commonPlayerInfoDict)
        }
        
    }
    
    func getCommonTeamRoster(teamID: Int, completed: @escaping (_ teamArray: [Dictionary<String, AnyObject>]) -> ()) {
        
        let urlString = "\(getBaseURL())\(TEAM_ROSTER)\(SELECTED_LEAGUE)\(SELECTED_SEASON)\(TEAM_ID)\(teamID)"
        //print(urlString)
        let queryURL = URL(string: urlString)!
        
        var commonTeamRosterArray = [Dictionary<String, AnyObject>]()
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject> {
                
                let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>] ?? []
                let commonTeamRoster = resultSets.first ?? [:]
                
                let headers = commonTeamRoster["headers"] as? [AnyObject] ?? []
                
                let rowSet = commonTeamRoster["rowSet"] as? [AnyObject] ?? []
                
                for i in 0 ..< rowSet.count {
                    
                    let rowSetValues = rowSet[i] as? [AnyObject] ?? []
                    var teamPlayerDict = Dictionary<String, AnyObject>()
                    
                    for j in 0 ..< min(headers.count, rowSetValues.count) {
                        teamPlayerDict.updateValue(rowSetValues[j], forKey: (headers[j] as? String) ?? "")
                    }
                    
                    commonTeamRosterArray.append(teamPlayerDict)
                    
                }
                
                //print(commonTeamRosterArray)
                
            }
            
            completed(commonTeamRosterArray)
        }
        
    }
    
    func getFranchiseHistory(completed: @escaping (_ franchiseHistoryArray: [AnyObject]) -> ()) {
        
        let urlString = "\(getBaseURL())\(TEAM_HISTORY)\(SELECTED_LEAGUE)"
        print(urlString)
        let queryURL = URL(string: urlString)!
        
        var franchiseHistoryArray = [AnyObject]()
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject> {
                
                let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>] ?? []
                let franchiseHistory = resultSets.first ?? [:]
                
                let headers = franchiseHistory["headers"] as? [AnyObject] ?? []
                
                let rowSet = franchiseHistory["rowSet"] as? [AnyObject] ?? []
                
                for i in 0 ..< rowSet.count {
                    
                    let rowSetValues = rowSet[i] as? [AnyObject] ?? []
                    var franchiseDict = Dictionary<String, AnyObject>()
                    
                    for j in 0 ..< min(headers.count, rowSetValues.count) {
                        franchiseDict.updateValue(rowSetValues[j], forKey: (headers[j] as? String) ?? "")
                    }
                    
                    franchiseHistoryArray.append(franchiseDict as AnyObject)
                    
                }
                
                //print(franchiseHistoryArray)
                
            }
            
            completed(franchiseHistoryArray)
        }
        
    }
    
    func getTeamStandings(completed: @escaping (_ teamStandingsArray: [AnyObject]) -> ()) {
        
        let urlString = "\(getBaseURL())\(LEAGUE_STANDINGS)\(SELECTED_LEAGUE)\(SELECTED_SEASON)\(SEASON_TYPE_REGULAR)"
        
        let queryURL = URL(string: urlString)!
        print(urlString)
        var standingsArray = [AnyObject]()
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject> {
                
                let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>] ?? []
                let standings = resultSets.first ?? [:]
                
                let headers = standings["headers"] as? [AnyObject] ?? []
                
                let rowSet = standings["rowSet"] as? [AnyObject] ?? []
                
                for i in 0 ..< rowSet.count {
                    
                    let rowSetValues = rowSet[i] as? [AnyObject] ?? []
                    var standingsDict = Dictionary<String, AnyObject>()
                    
                    for j in 0 ..< min(headers.count, rowSetValues.count) {
                        standingsDict.updateValue(rowSetValues[j], forKey: (headers[j] as? String) ?? "")
                    }
                    
                    standingsArray.append(standingsDict as AnyObject)
                    
                }
                
                //print(franchiseHistoryArray)
                
            }
            
            completed(standingsArray)
        }
        
        
    }
    
    func getPlayerCareerStats(playerID: Int, completed: @escaping (_ playerCareerRegularStats: Dictionary<String, AnyObject>,_ playerCareerPlayoffStats: Dictionary<String, AnyObject> ) -> ()) {
        
        let urlString = "\(getBaseURL())\(PLAYER_CAREER_STATS)\(SELECTED_LEAGUE)\(PER_MODE_GAME)\(PLAYER_ID)\(playerID)"
        let queryURL = URL(string: urlString)!
        
        var playerCareerRegularStats = Dictionary<String, AnyObject>()
        var playerCareerPlayoffStats = Dictionary<String, AnyObject>()
        
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject> {
                
                let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>] ?? []
                let careerTotalsRegularSeason = (resultSets.count > 1 ? resultSets[1] : [:])
                
                var headers = careerTotalsRegularSeason["headers"] as? [AnyObject] ?? []
                
                var rowSet = careerTotalsRegularSeason["rowSet"] as? [AnyObject] ?? []
                
                if rowSet.isEmpty == false {
                    
                    var rowSetValues = rowSet[0] as? [AnyObject] ?? []
                    
                    
                    for i in 0 ..< min(headers.count, rowSetValues.count) {
                        playerCareerRegularStats.updateValue(rowSetValues[i], forKey: (headers[i] as? String) ?? "")
                    }
                    
                    //print(overallPlayerStatsDict)
                }
                
                let careerTotalsPostSeason = (resultSets.count > 3 ? resultSets[3] : [:])
                
                headers = careerTotalsPostSeason["headers"] as? [AnyObject] ?? []
                
                rowSet = careerTotalsPostSeason["rowSet"] as? [AnyObject] ?? []
                
                if rowSet.isEmpty == false {
                    
                    var rowSetValues = rowSet[0] as? [AnyObject] ?? []
                    
                    
                    for i in 0 ..< min(headers.count, rowSetValues.count) {
                        playerCareerPlayoffStats.updateValue(rowSetValues[i], forKey: (headers[i] as? String) ?? "")
                    }
                    
                    //print(overallPlayerStatsDict)
                }
                
            }
            print("Completed: \(urlString)")
            completed(playerCareerRegularStats, playerCareerPlayoffStats)
        }
        
        
    }
    
    //refactor this (consolidate url string, switch statement)
    
    func getTeamSeasonStatsURL(teamID: Int, measureType: MeasureType) -> String {
        
        if measureType == MeasureType.RegularAdvanced {
        
            return "\(getBaseURL())\(TEAM_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_REGULAR)\(SELECTED_LEAGUE)\(MEASURE_TYPE_ADVANCED)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(TEAM_ID)\(teamID)"
    
        }
        
        else if measureType == MeasureType.PostBase {
            
            return "\(getBaseURL())\(TEAM_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_POST)\(SELECTED_LEAGUE)\(MEASURE_TYPE_BASE)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(TEAM_ID)\(teamID)"
            
        }
        
        else if measureType == MeasureType.PostAdvanced {
            
            return "\(getBaseURL())\(TEAM_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_POST)\(SELECTED_LEAGUE)\(MEASURE_TYPE_ADVANCED)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(TEAM_ID)\(teamID)"
            
        }
        
        else { //return RegularBase
            
            return "\(getBaseURL())\(TEAM_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_REGULAR)\(SELECTED_LEAGUE)\(MEASURE_TYPE_BASE)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(TEAM_ID)\(teamID)"
        }
        
    }
    
    func getTeamSeasonStats(teamID: Int, measureType: MeasureType, completed: @escaping (_ teamStats: Dictionary<String, AnyObject>) -> ()) {
        
        let urlString = getTeamSeasonStatsURL(teamID: teamID, measureType: measureType)
        let queryURL = URL(string: urlString)!
        var overallTeamDashboardDict = Dictionary<String, AnyObject>()
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject> {
                
                let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>] ?? []
                let overallTeamDashboard = resultSets.first ?? [:]
                
                let headers = overallTeamDashboard["headers"] as? [AnyObject] ?? []
                //print(headers[0])
                
                let rowSet = overallTeamDashboard["rowSet"] as? [AnyObject] ?? []
                
                if rowSet.isEmpty == false {
                
                    let rowSetValues = rowSet[0] as? [AnyObject] ?? []
                    //print(rowSetValues[0])
                
                    for i in 0 ..< min(headers.count, rowSetValues.count) {
                        overallTeamDashboardDict.updateValue(rowSetValues[i], forKey: (headers[i] as? String) ?? "")
                    }
                
                    //print(overallTeamDashboardDict)
                    
                }
                
            }
            
            completed(overallTeamDashboardDict)
        }
        
    }
    
    func getPlayerSeasonStatsURL(playerID: Int, measureType: MeasureType) -> String {
        
        
        if measureType == MeasureType.RegularAdvanced {
            
            return "\(getBaseURL())\(PLAYER_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_REGULAR)\(SELECTED_LEAGUE)\(MEASURE_TYPE_ADVANCED)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(PLAYER_ID)\(playerID)"
            
        }
            
        else if measureType == MeasureType.PostBase {
            
            return "\(getBaseURL())\(PLAYER_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_POST)\(SELECTED_LEAGUE)\(MEASURE_TYPE_BASE)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(PLAYER_ID)\(playerID)"
            
        }
            
        else if measureType == MeasureType.PostAdvanced {
            
            return "\(getBaseURL())\(PLAYER_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_POST)\(SELECTED_LEAGUE)\(MEASURE_TYPE_ADVANCED)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(PLAYER_ID)\(playerID)"
            
        }
            
        else { //return RegularBase
            
            return "\(getBaseURL())\(PLAYER_SEASON_STATS)\(SELECTED_SEASON)\(SEASON_TYPE_REGULAR)\(SELECTED_LEAGUE)\(MEASURE_TYPE_BASE)\(PER_MODE_GAME)\(PLUS_MINUS_NO)\(PACE_ADJUST_NO)\(RANK)\(OUTCOME)\(LOCATION)\(MONTH)\(SEASON_SEGMENT)\(DATE_FROM)\(DATE_TO)\(OPPONENT_TEAM_ID)\(VS_CONFERENCE)\(VS_DIVISION)\(GAME_SEGMENT)\(PERIOD)\(LAST_N_GAMES)\(PLAYER_ID)\(playerID)"
        }
        
        
    }
    
    func getPlayerSeasonStats(playerID: Int, measureType: MeasureType, completed: @escaping (_ overallSeasonDict: Dictionary<String, AnyObject>,_ playerYearStats: [AnyObject] ) -> ()) {
        
        let urlString = getPlayerSeasonStatsURL(playerID: playerID, measureType: measureType)
        let queryURL = URL(string: urlString)!
        
        var overallPlayerStatsDict = Dictionary<String, AnyObject>()
        var playerYearStatsArray = [AnyObject]()
        
        Alamofire.request(queryURL, headers: getHeaders()).responseJSON { response in
            
            let result = response.result
            
            if let baseDict = result.value as? Dictionary<String, AnyObject>,
               let resultSets = baseDict["resultSets"] as? [Dictionary<String, AnyObject>] {
                
                let overallStats = resultSets.first ?? [:]
                var headers = (overallStats["headers"] as? [AnyObject]) ?? []
                
                var rowSet = (overallStats["rowSet"] as? [AnyObject]) ?? []
                
                if rowSet.isEmpty == false {
                
                    if let rowSetValues = rowSet[0] as? [AnyObject] {
                
                        for i in 0 ..< min(headers.count, rowSetValues.count) {
                            if let key = headers[i] as? String {
                                overallPlayerStatsDict.updateValue(rowSetValues[i], forKey: key)
                            }
                        }
                    }
                
                    //print(overallPlayerStatsDict)
                
                }
                
                let playerYearStats = resultSets.count > 1 ? (resultSets.count > 1 ? resultSets[1] : [:]) : [:]
                headers = (playerYearStats["headers"] as? [AnyObject]) ?? []
                
                rowSet = (playerYearStats["rowSet"] as? [AnyObject]) ?? []
                
                if rowSet.isEmpty == false {
                
                    for i in 0 ..< rowSet.count {
                        
                        guard let rowSetValues = rowSet[i] as? [AnyObject] else { continue }
                        var playerYearDict = Dictionary<String, AnyObject>()
                        
                        for j in 0 ..< min(headers.count, rowSetValues.count) {
                            if let key = headers[j] as? String {
                                playerYearDict.updateValue(rowSetValues[j], forKey: key)
                            }
                        }
                        
                        playerYearStatsArray.append(playerYearDict as AnyObject)
                        
                        }
                    
                    //print(playerYearStatsArray)
            
                }
                
            }
            print("Completed: \(urlString)")
            completed(overallPlayerStatsDict, playerYearStatsArray)
        }
        
    }
    
    func getWebImage(urlString : String, isSVG: Bool, completed: @escaping (_ image: UIImage ) -> ()) {
        
        guard let url = URL(string: urlString) else {return }
        URLSession.shared.dataTask(with: url) { (data, response, error) in
            if error != nil {
                print("Failed fetching image:", error!)
                completed(UIImage())
                return
            }
            
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                print("Not a proper HTTPURLResponse or statusCode")
                completed(UIImage())
                return
            }
            
            DispatchQueue.main.async {
                
                if isSVG {
                    if let svgImage = SVGKImage(data: data!) {
                        completed(svgImage.uiImage)
                    } else {
                        print("SVG not loaded")
                        completed(UIImage())
                    }
                } else {
                    completed(UIImage(data: data!)!)
                }
            }
            }.resume()
        
    }
    
}

