#!/bin/bash

# Správa rozpočtu Městské knihovny Polička
# Spustitelný skript pro spuštění aplikace

set -e

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Správa rozpočtu Městské knihovny Polička                ║"
echo "║  Inicializace...                                          ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Zkontroluj Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Chyba: Python3 není nainstalován"
    exit 1
fi

# Zkus vytvořit/aktivovat virtuální prostředí (pokud systém nemá python3-venv, fallback na --user)
USE_VENV=1
if [ ! -d "venv" ]; then
    echo "📦 Vytváření virtuálního prostředí..."
    if ! python3 -m venv venv; then
        echo "⚠️  Nepodařilo se vytvořit venv (chybí balíček python3-venv). Pokračuji bez venv (pip --user)."
        USE_VENV=0
    fi
fi

if [ "$USE_VENV" -eq 1 ]; then
    echo "🔌 Aktivace virtuálního prostředí..."
    if [ -f "venv/bin/activate" ]; then
        # shellcheck disable=SC1091
        if ! source venv/bin/activate; then
            echo "⚠️  Nepodařilo se aktivovat venv. Pokračuji bez venv (pip --user)."
            USE_VENV=0
        fi
    else
        echo "⚠️  Venv je neúplné (chybí venv/bin/activate). Pokračuji bez venv (pip --user)."
        USE_VENV=0
    fi
fi

# Instaluj dependencies
echo "📚 Instalace závislostí..."
if [ "$USE_VENV" -eq 1 ]; then
    pip install -q -r requirements.txt || pip install -q --no-binary markupsafe -r requirements.txt
else
    python3 -m pip install --user -q -r requirements.txt || python3 -m pip install --user -q --no-binary markupsafe -r requirements.txt
fi

# Inicializuj databázi, pokud neexistuje
if [ ! -f "library_budget.db" ]; then
    echo "🗄️  Inicializace databáze..."
    python3 init_db.py
fi

# Inicializuj AI asistenta
echo "🤖 Inicializace AI asistenta..."
python3 init_ai.py

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Správa rozpočtu Městské knihovny Polička                ║"
echo "║  http://localhost:5001                                    ║"
echo "║  Stiskni CTRL+C pro zastavení                             ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Spusť aplikaci
python3 run.py
