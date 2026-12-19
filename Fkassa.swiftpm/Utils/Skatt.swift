import SwiftUI
import Foundation

let cur_year: Int = Calendar(identifier: .gregorian).dateComponents([.year], from: .now).year!

// MARK: - Skattetabell
struct Skattetabell: Codable {
    let resultCount, offset, limit, queryTime: Int
    let results: [Result]
}

// MARK: - Result
struct Result: Codable {
    let kyrkoavgift, summaInklKyrkoavgift, församling, kommunalSkatt: String
    let församlingsKod, kommun, begravningsAvgift, landstingsSkatt, summaExklKyrkoavgift, år: String
    
    enum CodingKeys: String, CodingKey {
        case kyrkoavgift
        case summaInklKyrkoavgift = "summa, inkl. kyrkoavgift"
        case församling
        case kommunalSkatt = "kommunal-skatt"
        case församlingsKod = "församlings-kod"
        case kommun
        case begravningsAvgift = "begravnings-avgift"
        case landstingsSkatt = "landstings-skatt"
        case summaExklKyrkoavgift = "summa, exkl. kyrkoavgift"
        case år
    }
}

// MARK: - Skattekolumn
struct Skattekolumn: Codable {
    let next: String
    let resultCount, offset, limit, queryTime: Int
    let results: [KolumnResult]
}

// MARK: - Result
struct KolumnResult: Codable {
    let kolumn2, kolumn3, kolumn4, kolumn5: String
    let kolumn6, kolumn7, tabellnr, antalDgr: String
    let inkomstTOM, år, inkomstFrOM, kolumn1: String
    
    enum CodingKeys: String, CodingKey {
        case kolumn2 = "kolumn 2"
        case kolumn3 = "kolumn 3"
        case kolumn4 = "kolumn 4"
        case kolumn5 = "kolumn 5"
        case kolumn6 = "kolumn 6"
        case kolumn7 = "kolumn 7"
        case tabellnr
        case antalDgr = "antal dgr"
        case inkomstTOM = "inkomst t.o.m."
        case år
        case inkomstFrOM = "inkomst fr.o.m."
        case kolumn1 = "kolumn 1"
    }
}

extension String {
    var urlEncoded: String? {
        let allowedCharacterSet = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "~-_.åäöÅÄÖ"))
        return self.addingPercentEncoding(withAllowedCharacters: allowedCharacterSet)
    }
}

class Skatt: ObservableObject {
    
    func getSkattekolumn1(tabell: Int, lön: Int, år: Int) async throws -> Int {    
        
        if (lön < 2000)
            {
            return 0
        }
        
        var components = URLComponents(string: "https://skatteverket.entryscape.net")!
        components.path = "/rowstore/dataset/88320397-5c32-4c16-ae79-d36d95b17b95?tabellnr=\(tabell)&%C3%A5r=\(år)&_limit=500&_offset=36"
        guard let url = components.url else { fatalError("Missing URL") }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            print("network error")
            return 0
        }
        
        let skattekolumner = try JSONDecoder().decode(Skattekolumn.self, from: data)
        // över 80000kr så beräknas det i % istället
        
        // Hitta närmaste fr.o.m lön i 
        var index = 0
        for i in 0..<skattekolumner.limit
        {
            let col = skattekolumner.results[i]
            let from = Int(col.inkomstFrOM)!
            if (from > lön){ break }
            index = i
        }
        if (index == skattekolumner.limit)
            {
            index -= 1
        }
        
        let skatt = Int(round(Float(skattekolumner.results[index].kolumn1)!))
        if (skatt < 100)
        {
            return Int(round(Double(skatt) / 100.0 * Double(lön)))
        }
    
        return skatt
    }
    
    func getSkattetabell(kommun: String, kyrka: Bool = false, år: Int) async throws -> Int {
        
        var components = URLComponents(string: "https://skatteverket.entryscape.net")!
        components.path = "/rowstore/dataset/c67b320b-ffee-4876-b073-dd9236cd2a99?kommun=\(kommun.uppercased())&%C3%A5r=\(år)&_limit=100&_offset=0"
        guard let url = components.url else { fatalError("Missing URL") }
                
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
               print("network error")
            return 0
        }
        
        let skattetabell = try JSONDecoder().decode(Skattetabell.self, from: data)
        // Församling spelar ingen roll så ta första bästa
        if (kyrka) {
            let tabellnr = Int(round(Float(skattetabell.results.first!.summaInklKyrkoavgift)!))
            return tabellnr
        }
        else{
            let tabellnr = Int(round(Float(skattetabell.results.first!.summaExklKyrkoavgift)!))
            return tabellnr
        }
    }
}
