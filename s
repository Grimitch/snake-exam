#include <iostream>
#include <conio.h>
#include <windows.h>
#include <fstream>
using namespace std;

/// Базовий клас для додатків
class Application {
public:
    virtual void Run() = 0; // Поліморфізм
    virtual ~Application() {} // Віртуальний деструктор
};

/// Клас Game – основна гра "Змійка"
class Game : public Application {
private:
    bool gameOver;
    const int width = 20;
    const int height = 20;
    int x, y, fruitX, fruitY;
    int score;
    int tailX[100], tailY[100];
    int nTail;
    int speed;
    int applesEaten;
    enum eDirection { STOP = 0, LEFT, RIGHT, UP, DOWN };
    eDirection dir;

    int& recordScore; // посилання на рекорд

public:
    /// Конструктор за замовчуванням
    Game(int& rec) : recordScore(rec) {
        Setup();
    }

    /// Конструктор з параметрами
    Game(int& rec, int startSpeed) : recordScore(rec) {
        speed = startSpeed;
        Setup();
    }

    /// Деструктор – зберігає рекорд у файл
    ~Game() {
        ofstream fout("record.txt");
        if (fout.is_open()) {
            fout << recordScore;
            fout.close();
        }
        cout << "\n[Game Over] Рекорд збережено у файл.\n";
    }

    /// Ініціалізація гри
    void Setup() {
        gameOver = false;
        dir = STOP;
        x = width / 2;
        y = height / 2;
        fruitX = rand() % width;
        fruitY = rand() % height;
        score = 0;
        nTail = 0;
        if (speed == 0) speed = 150;
        applesEaten = 0;
    }

    /// Малювання інтерфейсу
    void Draw() {
        system("cls");
        cout << "╔";
        for (int i = 0; i < width; i++) cout << "═";
        cout << "╗   SCORE: " << score << "   RECORD: " << recordScore
            << "   SPEED: " << (200 - speed) / 10 << endl;

        for (int i = 0; i < height; i++) {
            cout << "║";
            for (int j = 0; j < width; j++) {
                if (i == y && j == x)
                    cout << "O";
                else if (i == fruitY && j == fruitX)
                    cout << "@";
                else {
                    bool print = false;
                    for (int k = 0; k < nTail; k++) {
                        if (tailX[k] == j && tailY[k] == i) {
                            cout << "o";
                            print = true;
                        }
                    }
                    if (!print) cout << " ";
                }
            }
            cout << "║" << endl;
        }

        cout << "╚";
        for (int i = 0; i < width; i++) cout << "═";
        cout << "╝" << endl;
    }

    /// Управління
    void Input() {
        if (_kbhit()) {
            switch (_getch()) {
            case 'a': if (dir != RIGHT) dir = LEFT; break;
            case 'd': if (dir != LEFT) dir = RIGHT; break;
            case 'w': if (dir != DOWN) dir = UP; break;
            case 's': if (dir != UP) dir = DOWN; break;
            case 'p': gameOver = true; break;
            }
        }
    }

    /// Логіка
    void Logic() {
        int prevX = tailX[0];
        int prevY = tailY[0];
        int prev2X, prev2Y;
        tailX[0] = x;
        tailY[0] = y;
        for (int i = 1; i < nTail; i++) {
            prev2X = tailX[i];
            prev2Y = tailY[i];
            tailX[i] = prevX;
            tailY[i] = prevY;
            prevX = prev2X;
            prevY = prev2Y;
        }

        switch (dir) {
        case LEFT:  x--; break;
        case RIGHT: x++; break;
        case UP:    y--; break;
        case DOWN:  y++; break;
        default: break;
        }

        if (x >= width  x < 0  y >= height || y < 0)
            gameOver = true;

        for (int i = 0; i < nTail; i++)
            if (tailX[i] == x && tailY[i] == y)
                gameOver = true;

        if (x == fruitX && y == fruitY) {
            this->score += 10;
            fruitX = rand() % width;
            fruitY = rand() % height;
            nTail++;
            applesEaten++;
            if (applesEaten % 5 == 0 && speed > 50) {
                speed -= 20;
            }
        }
    }
        void Run() override {
        Setup();
        while (!gameOver) {
            Draw();
            Input();
            Logic();
            Sleep(speed);
        }
        if (score > recordScore) recordScore = score;
    }
};

/// Клас Menu – головне меню гри
class Menu : public Application {
private:
    int recordScore;

    /// Завантаження рекорду з файлу
    void LoadRecord() {
        ifstream fin("record.txt");
        if (fin.is_open()) {
            fin >> recordScore;
            fin.close();
        }
        else {
            recordScore = 0;
        }
    }

public:
    /// Конструктор
    Menu() {
        LoadRecord();
    }

    /// Відображення меню
    void Run() override {
        while (true) {
            system("cls");
            cout << "=============================\n";
            cout << "        SNAKE GAME\n";
            cout << "=============================\n";
            cout << "1. Start game\n";
            cout << "2. Exit\n";
            cout << "-----------------------------\n";
            cout << "Record: " << recordScore << "\n";
            cout << "Choose an option: ";

            char choice;
            cin >> choice;

            if (choice == '1') {
                Game game(recordScore);
                game.Run();
                EndMenu();
            }
            else if (choice == '2') {
                return;
            }
        }
    }

    /// Меню після завершення гри
    void EndMenu() {
        while (true) {
            system("cls");
            cout << "=============================\n";
            cout << "          GAME OVER\n";
            cout << "=============================\n";
            cout << "Record: " << recordScore << endl;
            cout << "-----------------------------\n";
            cout << "1. Play again\n";
            cout << "2. Exit\n";
            cout << "Choose: ";

            char choice;
            cin >> choice;

            if (choice == '1') {
                Game game(recordScore, 120); // конструктор з параметрами
                game.Run();
            }
            else if (choice == '2') {
                return;
            }
        }
    }
};
/// Головна функція
int main() {
    Application* app = new Menu();
    app->Run();
    delete app;
}
