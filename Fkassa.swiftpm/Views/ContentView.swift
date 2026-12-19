import SwiftUI
import Combine
import Foundation
import SwiftUIKit

struct HelpButton: View {
    var action : () -> Void
    
    var body: some View {
        Button(action: action, label: {
            ZStack {
                Circle()
                    .strokeBorder(Color.primary, lineWidth: 0.5)
                    .background(Circle().foregroundColor(Color.secondary))
                    .shadow(color: Color.black.opacity(0.3), radius: 1)
                    .frame(width: 20, height: 20)
                Text("?").font(.system(size: 15, weight: .medium ))
            }
        })
        .buttonStyle(PlainButtonStyle())
    }
}

struct GrowingButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
         .fontWeight(.bold)
            .padding()
            .background(.secondary)
            .foregroundStyle(.secondary)
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 1.2 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

var animation: Animation {
    Animation.linear
}

struct Kommuner: Codable {
    let lista: [String]
}

struct Purchase: Identifiable {
    let price: Decimal
    let id = UUID()
}

func loadJson(filename fileName: String) -> [String]? {
    if let url = Bundle.main.url(forResource: fileName, withExtension: "json") {
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let jsonData = try decoder.decode(Kommuner.self, from: data)
            return jsonData.lista
        } catch {
            print("error:\(error)")
        }
    }
    print("file not found: \(fileName)")
    return ["error"]
}

let formatter: NumberFormatter = {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.groupingSize = 3
    formatter.groupingSeparator = " "
    formatter.zeroSymbol  = ""
    return formatter
}()

struct ContentView: View {
    private var skatteverket = Skatt()
    private var fkassa = Fkassa()
    @State var dagarPerVecka1: Int = 7
    @State var dagarPerVecka2: Int = 7
    @State var omfattning1: Int = 100
    @State var omfattning2: Int = 100
    @State var kyrka1: Bool = false
    @State var kyrka2: Bool = false
    @State var fack1: Bool = false
    @State var fack2: Bool = false
    @State private var salary1: Double? = nil
    @State private var salary2: Double? = nil
    @State private var kommun: String = ""
    @State private var netto1: Int = 0
    @State private var netto2: Int = 0
    @State private var skatt1: Int = 0
    @State private var skatt2: Int = 0
    @State private var proc1: Double = 0.0
    @State private var proc2: Double = 0.0
    @State private var utbetalning1: Int = 0
    @State private var utbetalning2: Int = 0
    @State var dataSource: [String]
    @State var shake = false
    @State var displaySheet = false
    @FocusState private var lön1IsFocused: Bool
    @FocusState private var lön2IsFocused: Bool
    @State private var show2ndPerson = true
    @State private var showBreakDown = false
    var options: [DropdownOption] = []
    @State private var inkomstår: Int = cur_year
    var years: [Int] = []
    @State private var tappedCell: Int = -1
    @State private var dagslön1 = 0
    @State private var dagslön2 = 0

    var uniqueKey: String {
        UUID().uuidString
    }   
    
    // This is the init of contentview
    init () {
        dataSource = loadJson(filename: "kommuner")!
        for i in 0..<dataSource.count {
            options.append(DropdownOption(key: uniqueKey, value: dataSource[i]))
        }
        for y in stride(from: cur_year, to: cur_year-5, by: -1) {
            years.append(y)    
        }
    }
    
    var body: some View {
        // Displaying a Lottie animation from the local StarAnimation.json file
        //LottieView(animation: .named("LottieLego")).playing(loopMode: LottieLoopMode.loop)
    
        NavigationStack { 
            Rectangle().frame(width: 0, height:20)
            Spacer()
            VStack {
                HStack {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.primary)
                            .frame(width: 25, height: 20, alignment: .leading)
                        CurrencyTextField("Månadslön", value: self.$salary1, alwaysShowFractions: false, numberOfDecimalPlaces: 0, currencySymbol: "kr")
                            .bold()
                            .multilineTextAlignment(TextAlignment.center)
                            .focused($lön1IsFocused)
                            .onTapGesture {
                                lön1IsFocused = false
                                //lön2IsFocused = false
                            }
                            .onReceive(Just(salary1)) { newValue in
                                if (newValue == 0)
                                {
                                    self.salary1 = nil
                                }
                            }
                            .toolbar {
                                ToolbarItemGroup(placement: .keyboard) {
                                    Spacer()
                                    Button("Klar") {
                                        lön1IsFocused = false
                                    }
                                }
                            }
                    }   .padding()
                        .background(Capsule().fill(.secondary))
                        .frame(width: 185, height: 50)
                    Toggle(isOn: $kyrka1) {
                        if (self.kyrka1)
                        {
                            Image(systemName: "book.closed.fill")
                                .foregroundColor(.primary)
                                .frame(width: 20, height: 20, alignment: .leading)
                        }
                        else
                        {
                            Image(systemName: "book.closed")
                                .foregroundColor(.primary)
                                .frame(width: 20, height: 20, alignment: .leading)
                        }
                        Text("Kyrkoavgift")
                    }.toggleStyle(.button)
                }
                HStack
                {
                    Toggle(isOn: $fack1) {
                        if (self.fack1)
                        {
                            Image(systemName: "person.badge.shield.checkmark.fill")
                                .foregroundColor(.primary)
                                .frame(width: 20, height: 20, alignment: .leading)
                        }
                        else
                        {
                            Image(systemName: "person.badge.shield.checkmark")
                                .foregroundColor(.primary)
                                .frame(width: 20, height: 20, alignment: .leading)
                        }
                        Text("+10%")
                    }.toggleStyle(.button)
                    Text("Dagar:")
                    Picker(selection: $dagarPerVecka1, label: Text("Dagar/v")) {
                        Text("7").tag(7)
                        Text("6").tag(6)
                        Text("5").tag(5)
                        Text("4").tag(4)
                        Text("3").tag(3)
                        Text("2").tag(2)
                        Text("1").tag(1)
                    }
                    Text("Omf.")
                    Picker(selection: $omfattning1, label: Text("Uttag")) {
                        Text("100%").tag(100)
                        Text("75%").tag(75)
                        Text("50%").tag(50)
                        Text("25%").tag(25)
                        Text("12.5%").tag(12)
                        Text("0%").tag(0)
                    }
                }.fixedSize()
                //Spacer()
                if (show2ndPerson)
                {
                    HStack {
                        HStack {
                            Image(systemName: "person.2.fill")
                                .foregroundColor(.primary)
                                .frame(width: 25, height: 20, alignment: .leading)
                            CurrencyTextField("Månadslön", value: self.$salary2, alwaysShowFractions: false, numberOfDecimalPlaces: 0, currencySymbol: "kr")
                                .bold()
                                .multilineTextAlignment(TextAlignment.center)
                                .focused($lön2IsFocused)
                                .onTapGesture {
                                    //lön1IsFocused = false
                                    lön2IsFocused = false
                                }
                                .onReceive(Just(salary2)) { newValue in
                                    if (newValue == 0)
                                    {
                                        self.salary2 = nil
                                    }
                                }      
                        }   .padding()
                            .background(Capsule().fill(.secondary))
                            .cornerRadius(5)
                            .frame(width: 185, height: 50)
                        Toggle(isOn: $kyrka2) {
                            if (self.kyrka2)
                            {
                                Image(systemName: "book.closed.fill")
                                    .foregroundColor(.primary)
                                    .frame(width: 20, height: 20, alignment: .leading)
                            }
                            else
                            {
                                Image(systemName: "book.closed")
                                    .foregroundColor(.primary)
                                    .frame(width: 20, height: 20, alignment: .leading)
                            }
                            Text("Kyrkoavgift")
                        }.toggleStyle(.button)
                    }
                    HStack
                    {
                        Toggle(isOn: $fack2) {
                            if (self.fack2)
                            {
                                Image(systemName: "person.badge.shield.checkmark.fill")
                                    .foregroundColor(.primary)
                                    .frame(width: 20, height: 20, alignment: .leading)
                            }
                            else
                            {
                                Image(systemName: "person.badge.shield.checkmark")
                                    .foregroundColor(.primary)
                                    .frame(width: 20, height: 20, alignment: .leading)
                            }
                            Text("+10%")
                        }.toggleStyle(.button)
                        Text("Dagar:")
                        Picker(selection: $dagarPerVecka2, label: Text("")) {
                            Text("7").tag(7)
                            Text("6").tag(6)
                            Text("5").tag(5)
                            Text("4").tag(4)
                            Text("3").tag(3)
                            Text("2").tag(2)
                            Text("1").tag(1)
                        }
                        Text("Omf.")
                        Picker(selection: $omfattning2, label: Text("Uttag")) {
                            Text("100%").tag(100)
                            Text("75%").tag(75)
                            Text("50%").tag(50)
                            Text("25%").tag(25)
                            Text("12.5%").tag(12)
                            Text("0%").tag(0)
                        }
                    }.fixedSize()
                }
                //Spacer()
                
                HStack{
                    Toggle(isOn: $show2ndPerson) {
                        Image(systemName: show2ndPerson ? "person.2.fill" : "person.2")
                            .foregroundColor(.primary)
                            .frame(width: 20, height: 20, alignment: .center)
                    }.toggleStyle(.button)
                        .onChange(of: show2ndPerson) { value in
                            if (value == false)
                            {
                                salary2 = nil
                                netto2 = 0
                                utbetalning2 = 0
                            }
                        }
                    
                    Group {
                        DropdownSelector(
                            placeholder: "Kommun",
                            options: options,
                            onOptionSelected: { option in
                                kommun = option.value
                            })
                        .shake($shake)
                        //.padding(.horizontal)
                    }
                    Text("År:")
                    Picker(selection: $inkomstår, label: Text("")) {
                        ForEach(years, id: \.self) { year in
                            Text(String(year)).tag(String(year))
                        }
                    }
                    //Text("In_ in komstår: \(String(cur_year))").padding()
                }.zIndex(1)
                
                //Spacer()
                // Small cells
                if (showBreakDown)
                    {
                    let row1 = 
                    switch tappedCell
                    {
                    case 1:
                        String(format: "%@ + %@", formatteraSumma(summa: netto1), formatteraSumma(summa: netto2))
                    case 2:
                        String(format: "%@ + %@", formatteraSumma(summa: netto1), formatteraSumma(summa: utbetalning2))
                    case 3:
                        String(format: "%@ + %@", formatteraSumma(summa: utbetalning1), formatteraSumma(summa: netto2))
                    case 4:
                        String(format: "%@ + %@", formatteraSumma(summa: utbetalning1), formatteraSumma(summa: utbetalning2))
                    case 5:
                        String(format: "Skatt: \n%@ \neller ca %.1f %%", formatteraSumma(summa: skatt1), proc1)
                    case 6:
                        String(format: "Skatt: 30 %% \nNetto: %@", formatteraSumma(summa: dagslön1, per: "dag"))
                    default:
                        ""
                    }
                    
                    let row2: String = show2ndPerson ? "" : ""
                    
                    largeCell(row1: row1, row2: row2, color: Color.green)      
                }
                else {
                    VStack {
                        HStack {
                            cell(person1: "lön", person2:show2ndPerson ? "lön" : "", summa: formatteraSumma(summa: netto1 + netto2), color: Color.green).onTapGesture{
                                if (show2ndPerson)
                                    {
                                    tappedCell = 1
                                }
                                else 
                                {
                                    tappedCell = 5
                                }
                                print("tapped \(tappedCell)")
                                withAnimation(.easeOut(duration: 0.4)) {
                                    self.showBreakDown = true
                                }
                            }
                            if (show2ndPerson)
                            {
                                cell(person1: "lön", person2:"fkassa", summa: formatteraSumma(summa: netto1 + utbetalning2), color: Color.green).onTapGesture{
                                    tappedCell = 2
                                    print("tapped \(tappedCell)")
                                    withAnimation(.easeOut(duration: 0.4)) {
                                        self.showBreakDown = true
                                    }
                                }
                            }
                        }
                        HStack {
                            cell(person1: "fkassa", person2:show2ndPerson ? "lön" : "", summa: formatteraSumma(summa:netto2 + utbetalning1), color: Color.green).onTapGesture{
                                if (show2ndPerson)
                                {
                                    tappedCell = 3
                                }
                                else 
                                {
                                    tappedCell = 6
                                }                               
                                print("tapped \(tappedCell)")
                                withAnimation(.easeOut(duration: 0.4)) {
                                    self.showBreakDown = true
                                }
                            }
                            if (show2ndPerson)
                            {
                                cell(person1: "fkassa", person2:"fkassa",  summa: formatteraSumma(summa:utbetalning1 + utbetalning2) , color: Color.green)        .onTapGesture{
                                    tappedCell = 4
                                    print("tapped \(tappedCell)")
                                    withAnimation(.easeOut(duration: 0.4)) {
                                        self.showBreakDown = true
                                    }
                                }
                            }
                        }
                    }
                }
                Spacer()
                HStack{
                    Spacer().overlay(
                        Button(action: {
                            if (lön1IsFocused || lön2IsFocused)
                                {
                                lön1IsFocused = false
                                lön2IsFocused = false
                            }
                            else
                            {
                                displaySheet = true
                            }
                        }, label:{ 
                            if (lön1IsFocused || lön2IsFocused)
                                {
                            Image(systemName: "arrowshape.down")
                            }
                            else
                            {
                                Text("?").foregroundStyle(Color.primary)
                            }
                        }
                              ).padding([.leading])).buttonStyle(.bordered)       
                        .sheet(isPresented: $displaySheet) {
                            ScrollView{
                                Text("Föräldrapenning").fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/).font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/).padding()
                                Text("""
Jag skapade den här appen då jag saknade en app för att räkna på min egen föräldrapenning. Tanken med den är att ge en snabb överblick av hushållets inkomst vid olika upplägg och det är lätt att ändra på parametrarna för att se förändringen direkt.

Skriv in din månadslön och eventuell partners, samt om ni är medlemmar i svenska kyrkan (påverkar skattetabell) och ifall ni får föräldralön från ert fack (vanligtvis 10% extra). Välj hur många dagar per vecka ni vill ta ut och omfattning, samt vilken kommun ni bor i (används för att hämta er skattetabell). Appen gör anrop till skatteverkets och scb:s API:er. 

Nettolönen baseras på kolumn 1 i er skattetabell (dvs jobbskatteavdraget är inkluderat). Fkassa-beloppet som visas är istället minus 30% preliminärskatt.

Observera att om ni väljer en omfattning mindre än 100%, så kan ni i verkligheten få mer än det belopp som visas då appen inte tar hänsyn till er deltidslön, då det avdraget är specifikt för ert avtal och arbetsplats.

Har ni förslag eller funderingar tar jag tacksamt emot dem.
""").padding(20)
                            }
                            Spacer()
                            HStack {
                                Spacer()
                                Button("Dölj"){
                                    displaySheet = false
                                }.frame(alignment: .leading).offset(x:-15,y:-15).padding()
                            }
                        }
                    Button(action: {
                        print("Button pressed!")
                        if (kommun == "")
                        {
                            shake = true
                            return
                        }
                        else
                        {
                            //lön1IsFocused = false
                            //lön2IsFocused = false
                        }
                        print(kommun.uppercased())
                        Task {
                            // Hämta skatt
                            if (salary1 != nil)
                            {
                                // Hämta skattetabell
                                let tabellnr = try await skatteverket.getSkattetabell(kommun: kommun, kyrka: kyrka1, år: inkomstår)
                                print("Skattetabell: \(tabellnr)")
                                
                                skatt1 = try await skatteverket.getSkattekolumn1(tabell: tabellnr, lön: Int(salary1!), år: inkomstår)
                                print("Skatt på lön: \(skatt1)")
                                netto1 = Int(salary1!) - skatt1
                                print("Lön efter skatt: \(netto1)")
                                proc1 = 100.0 * Double(skatt1) / Double(salary1!)
                                (utbetalning1, dagslön1) = try await fkassa.getUtbetalning(lön: Int(salary1!), dagar: dagarPerVecka1, omfattning: omfattning1, facklig: fack1, år: inkomstår)
                                print("fkassa \(utbetalning1)")
                            }
                            
                            if (salary2 != nil)
                            {
                                // Hämta skattetabell
                                let tabellnr = try await skatteverket.getSkattetabell(kommun: kommun, kyrka: kyrka2, år: inkomstår)
                                print("Skattetabell: \(tabellnr)")
                                skatt2 = try await skatteverket.getSkattekolumn1(tabell: tabellnr, lön: Int(salary2!), år: inkomstår)
                                print("Skatt på lön: \(skatt2)")
                                netto2 = Int(salary2!) - skatt2
                                print("Lön efter skatt: \(netto2)")
                                proc2 = 100.0 * Double(skatt2) / Double(salary2!)

                                (utbetalning2, dagslön2) = try await fkassa.getUtbetalning(lön: Int(salary2!), dagar: dagarPerVecka2, omfattning: omfattning2, facklig: fack2, år: inkomstår)
                                print(utbetalning2)
                            }
                        }
                    }, label: {
                        Text("Beräkna").fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                    }
                    )
                    .zIndex(0)
                    .buttonStyle(.bordered)
                    .frame(height:50)
                    
                    Spacer().overlay{
                        Button(action: {
                            salary1 = nil
                            salary2 = nil
                            netto1 = 0
                            netto2 = 0
                            utbetalning1 = 0
                            utbetalning2 = 0
                            skatt1 = 0
                            skatt2 = 0
                            proc1 = 0
                            proc2 = 0
                        }, label: {
                            Text("Rensa")
                                .foregroundStyle(.pink)
                        })
                        .zIndex(0)
                        .buttonStyle(.bordered)
                    }
                    
                    // TODO: Add settings
                    // skattekolumn
                    // skattetabell för på sjukpenning
                    // 
                }
                //Spacer()
            }
        }
    }
    
    func formatteraSumma(summa: Int, per: String = "mån") -> String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.groupingSeparator = " "
            formatter.groupingSize = 3
            return String("\(formatter.string(for: summa) ?? "0") kr/\(per)")
    }
    
    func largeCell(row1: String, row2: String, color: Color) -> some View {
        VStack {
            Text(row1).font(.title3).fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
            Text(row2).font(.title3).fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
        }
        .frame(maxWidth: show2ndPerson ? 340 : 175, maxHeight: 120)
        .padding(10)
        .background(color)
        .cornerRadius(10)
        .padding(10)
        .onTapGesture{
            print("tapped large cell")
            withAnimation(.easeOut(duration: 0.5)) {
                self.showBreakDown = false
            }
        }
    }
    
    func cell(person1: String, person2: String, summa: String, color: Color) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Group{
                    HStack{
                        Text(Image(systemName: "person.fill")) + 
                        Text(person1)
                        Spacer()
                        if (person2 != "")
                        {
                            Text(Image(systemName: "person.2.fill")) + 
                            Text(person2)
                        }
                    }
                }
                    .font(.caption)
                    .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)

                Text(summa)
                    .fontWeight(.semibold)
            }
            Spacer()
        }
        .frame(maxWidth: 175)
        .padding(10)
        .background(color)
        .cornerRadius(10)
        .padding(10)
    }
}
