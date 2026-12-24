import Combine
import Foundation

@MainActor
final class TaskStore: ObservableObject {
    @Published var tasks: [CodingTask] = [
        CodingTask(id: "hide_card", title: "Спрячь номер карты", category: "Строки", prompt: "Замени все символы номера карты, кроме последних четырёх, на *.", starterCode: "def hide_card(card):\n    # напиши решение\n    pass"),
        CodingTask(id: "same_parity", title: "Оставь ту же чётность", category: "Списки", prompt: "Верни числа той же чётности, что и первое число списка.", starterCode: "def same_parity(numbers):\n    # напиши решение\n    pass"),
        CodingTask(id: "is_valid", title: "Проверь строку", category: "Валидация", prompt: "Верни True, если строка состоит ровно из 4 или 6 цифр.", starterCode: "def is_valid(string):\n    # напиши решение\n    pass"),
        CodingTask(id: "convert", title: "Преобразуй регистр", category: "Строки", prompt: "Если строка содержит заглавные буквы, переведи её в нижний регистр; иначе оставь как есть.", starterCode: "def convert(string):\n    # напиши решение\n    pass"),
        CodingTask(id: "filter_anagrams", title: "Найди анаграммы", category: "Строки", prompt: "Верни слова из списка, которые являются анаграммами исходного слова.", starterCode: "def filter_anagrams(word, anagrams):\n    # напиши решение\n    pass"),
        CodingTask(id: "index_of_nearest", title: "Найди ближайший индекс", category: "Списки", prompt: "Верни индекс ближайшего к target числа. При равенстве выбери левый индекс.", starterCode: "def index_of_nearest(numbers, target):\n    # напиши решение\n    pass"),
        CodingTask(id: "get_biggest", title: "Собери максимальное число", category: "Алгоритмы", prompt: "Расположи числа так, чтобы их склейка была максимальной.", starterCode: "def get_biggest(numbers):\n    # напиши решение\n    pass")
    ]
}

