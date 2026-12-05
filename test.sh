#!/bin/bash
# Bateria de tests para C++ Module 04
# Uso: desde la raiz del repo (donde estan ex00..ex03), con el script FUERA del repo:
#   bash ~/test_cpp04.sh 2>&1 | tee ~/resultado_cpp04.txt

ROOT=$(pwd)
TMP=$(mktemp -d)
PASS=0
FAIL=0
CXX="c++ -Wall -Wextra -Werror -std=c++98"

ok()   { echo "  [OK] $1"; PASS=$((PASS+1)); }
ko()   { echo "  [KO] $1"; FAIL=$((FAIL+1)); }
info() { echo "  (info) $1"; }
sec()  { echo; echo "################ $1 ################"; }
sub()  { echo "--- $1"; }
bin()  { grep '^NAME' "$1/Makefile" | cut -d= -f2 | tr -d ' \t'; }
has()  { grep -qF -- "$2" "$1" && ok "$3" || { ko "$3"; echo "    no aparece: $2"; }; }
hasnt(){ grep -qF -- "$2" "$1" && { ko "$3"; echo "    aparece: $2"; } || ok "$3"; }
eq()   { [ "$2" == "$3" ] && ok "$1" || { ko "$1"; echo "    obtenido: $(printf '%q' "$2")"; echo "    esperado: $(printf '%q' "$3")"; }; }

vg() {
	local name=$1; shift
	valgrind --leak-check=full --show-leak-kinds=all --errors-for-leak-kinds=all \
		--error-exitcode=42 "$@" >/dev/null 2>"$TMP/vg.log"
	if [ $? -eq 42 ] || ! grep -q "All heap blocks were freed" "$TMP/vg.log"; then
		ko "valgrind $name"; grep -E "definitely|indirectly|ERROR SUMMARY|Invalid|free\(\)|uninitialised" "$TMP/vg.log" | head -6
	else
		ok "valgrind $name ($(grep -o '[0-9,]* allocs, [0-9,]* frees' "$TMP/vg.log"))"
	fi
}

# compila un test temporal con todos los .cpp del ejercicio salvo main.cpp
build() {
	local dir=$1 src=$2 out=$3 srcs
	srcs=$(cd "$dir" && ls *.cpp | grep -v '^main\.cpp$' | tr '\n' ' ')
	(cd "$dir" && $CXX -I. "$src" $srcs -o "$out" 2>"$TMP/e.log")
}

########################################################################
sec "GIT"
if git rev-parse --git-dir >/dev/null 2>&1; then
	FMT=$(git rev-parse --show-object-format 2>/dev/null)
	[ "$FMT" == "sha1" ] && ok "formato sha1" || info "formato $FMT (vogsphere necesita sha1)"
	echo "  remoto: $(git remote get-url origin 2>/dev/null || echo 'sin remoto')"
	echo "  ultimo commit: $(git log --oneline -1 2>/dev/null || echo 'ninguno')"
else
	info "no es un repositorio git"
fi

########################################################################
sec "ARCHIVOS"
# nombre de la clase base del ex02 (Animal o AAnimal)
ABASE=Animal; [ -f ex02/AAnimal.hpp ] && ABASE=AAnimal
need() {
	local dir=$1; shift
	for f in "$@"; do [ -f "$dir/$f" ] && ok "$dir/$f" || ko "$dir/$f FALTA"; done
	local extra
	extra=$(cd "$dir" && ls -A | grep -vE '\.(cpp|hpp|h)$' | grep -v '^Makefile$')
	[ -z "$extra" ] && ok "$dir sin archivos raros" || { ko "$dir tiene archivos que no son codigo:"; echo "$extra" | sed 's/^/      /'; }
}
C0="Animal.hpp Animal.cpp Dog.hpp Dog.cpp Cat.hpp Cat.cpp WrongAnimal.hpp WrongAnimal.cpp WrongCat.hpp WrongCat.cpp"
need ex00 Makefile main.cpp $C0
need ex01 Makefile main.cpp $C0 Brain.hpp Brain.cpp
need ex02 Makefile main.cpp $ABASE.hpp $ABASE.cpp Dog.hpp Dog.cpp Cat.hpp Cat.cpp Brain.hpp Brain.cpp
need ex03 Makefile main.cpp AMateria.hpp AMateria.cpp Ice.hpp Ice.cpp Cure.hpp Cure.cpp \
	Character.hpp Character.cpp MateriaSource.hpp MateriaSource.cpp ICharacter.hpp IMateriaSource.hpp
sub "Raiz del repo"
ROOTEXTRA=$(ls -A | grep -vE "^(ex00|ex01|ex02|ex03|\.git)$")
[ -z "$ROOTEXTRA" ] && ok "raiz limpia (solo ex00..ex03)" || { ko "sobra en la raiz (no lo subas):"; echo "$ROOTEXTRA" | sed 's/^/      /'; }

########################################################################
sec "REGLAS GENERALES"
BAD=$(grep -nE "printf|[^a-z]alloc\(|[^a-z]free\(|using +namespace|friend" ex0*/*.cpp ex0*/*.hpp)
[ -z "$BAD" ] && ok "nada prohibido" || { ko "prohibido:"; echo "$BAD"; }
BAD=$(grep -nE "#include *<(vector|list|map|set|deque|stack|queue|algorithm)>" ex0*/*.cpp ex0*/*.hpp)
[ -z "$BAD" ] && ok "sin STL" || ko "STL: $BAD"
sub "Include guards, headers sin codigo y compilables solos"
for h in ex0*/*.hpp; do
	if ! grep -qE "^#\s*ifndef" "$h" || ! grep -qE "^#\s*define" "$h" || ! grep -qE "^#\s*endif" "$h"; then
		ko "$h sin include guards"; continue; fi
	# {} vacio permitido (destructores de las interfaces del subject)
	grep -vE "\{\s*\}" "$h" | grep -qE "\)\s*(const)?\s*\{" && { ko "$h tiene codigo"; continue; }
	echo "#include \"$ROOT/$h\"" | $CXX -x c++ -fsyntax-only - 2>/dev/null && ok "$h" || ko "$h no compila solo"
done
sub "Forma canonica ortodoxa"
ocf() {
	local h=$1 c=$2 miss=""
	grep -qE "^\s*$c\s*\(\s*(void)?\s*\)\s*;" "$h"                          || miss="$miss default"
	grep -qE "^\s*$c\s*\(\s*(const\s+$c|$c\s+const)\s*&\s*\w*\s*\)\s*;" "$h"   || miss="$miss copia"
	grep -qE "$c\s*&\s*operator\s*=\s*\(\s*(const\s+$c|$c\s+const)\s*&" "$h"    || miss="$miss operator="
	grep -qE "~$c\s*\(\s*(void)?\s*\)\s*;" "$h"                              || miss="$miss destructor"
	[ -z "$miss" ] && ok "$h" || ko "$h: falta$miss"
}
for c in Animal Dog Cat WrongAnimal WrongCat; do ocf ex00/$c.hpp $c; done
for c in Animal Dog Cat WrongAnimal WrongCat Brain; do ocf ex01/$c.hpp $c; done
for c in $ABASE Dog Cat Brain; do ocf ex02/$c.hpp $c; done
for c in AMateria Ice Cure Character MateriaSource; do ocf ex03/$c.hpp $c; done
sub "virtual"
for d in ex00 ex01; do
	grep -qE "virtual\s+~Animal" $d/Animal.hpp && ok "$d: ~Animal virtual" || ko "$d: ~Animal no es virtual"
	grep -qE "virtual.*makeSound" $d/Animal.hpp && ok "$d: makeSound virtual en Animal" || ko "$d: makeSound no es virtual"
	grep -qE "virtual.*makeSound" $d/WrongAnimal.hpp && ko "$d: makeSound de WrongAnimal NO debe ser virtual" || ok "$d: makeSound de WrongAnimal no virtual"
	grep -qE "^\s*protected\s*:" $d/Animal.hpp && grep -qE "std::string\s+type\s*;" $d/Animal.hpp \
		&& ok "$d: std::string type protegido" || ko "$d: falta 'std::string type' protected"
done
grep -qE "makeSound.*=\s*0\s*;" ex02/$ABASE.hpp && ok "ex02: makeSound virtual pura (= 0)" || ko "ex02: makeSound no es virtual pura"
grep -qE "virtual\s+~$ABASE" ex02/$ABASE.hpp && ok "ex02: destructor virtual" || ko "ex02: destructor no virtual"
grep -qE "clone.*=\s*0\s*;" ex03/AMateria.hpp && ok "ex03: clone virtual pura" || ko "ex03: clone no es virtual pura"
grep -qE "virtual\s+~AMateria" ex03/AMateria.hpp && ok "ex03: ~AMateria virtual" || ko "ex03: ~AMateria no es virtual"
for d in ex01 ex02; do
	grep -qE "std::string\s+ideas\s*\[\s*(100|\w+)\s*\]" $d/Brain.hpp && ok "$d: Brain tiene ideas[100]" || ko "$d: falta std::string ideas[100]"
	for c in Dog Cat; do
		awk '/private:/{p=1} /public:|protected:/{p=0} p' $d/$c.hpp | grep -qE "Brain\s*\*" \
			&& ok "$d: $c tiene Brain* privado" || ko "$d: $c sin Brain* privado"
	done
done

########################################################################
sec "MAKEFILES"
for d in ex00 ex01 ex02 ex03; do
	M=$d/Makefile; miss=""
	for r in NAME all: clean: fclean: re:; do grep -q "^$r" $M || miss="$miss $r"; done
	grep -q -- "-Wall" $M && grep -q -- "-Wextra" $M && grep -q -- "-Werror" $M || miss="$miss flags"
	grep -q -- "-std=c++98" $M || miss="$miss -std=c++98"
	[ -z "$miss" ] && ok "$d: reglas y flags" || ko "$d: falta$miss"
	make -s -C $d fclean >/dev/null 2>&1
	make -C $d >"$TMP/mk.log" 2>&1 && ok "$d compila" || { ko "$d no compila"; tail -8 "$TMP/mk.log"; continue; }
	make -C $d 2>&1 | grep -qE "Nothing to be done|up to date" && ok "$d no relink" || ko "$d relink"
	make -s -C $d clean; ls $d/*.o >/dev/null 2>&1 && ko "$d clean deja .o" || ok "$d clean"
	make -s -C $d fclean; [ -f "$d/$(bin $d)" ] && ko "$d fclean deja binario" || ok "$d fclean"
	make -s -C $d re >/dev/null 2>&1 && [ -f "$d/$(bin $d)" ] && ok "$d re" || ko "$d re"
done
sub "g++ y clang++"
for cc in g++ clang++; do
	command -v $cc >/dev/null || { info "$cc no instalado"; continue; }
	for d in ex00 ex01 ex02 ex03; do
		(cd $d && $cc -Wall -Wextra -Werror -std=c++98 *.cpp -o "$TMP/b" 2>"$TMP/cc.log") \
			&& ok "$cc $d" || { ko "$cc $d"; head -5 "$TMP/cc.log"; }
	done
done

########################################################################
sec "EX00 - Polymorphism"
cat > "$TMP/t0.cpp" <<'EOF'
#include "Animal.hpp"
#include "Dog.hpp"
#include "Cat.hpp"
#include "WrongAnimal.hpp"
#include "WrongCat.hpp"
#include <iostream>
int main(void)
{
	const Animal		*meta = new Animal();
	const Animal		*j = new Dog();
	const Animal		*i = new Cat();
	const WrongAnimal	*wmeta = new WrongAnimal();
	const WrongAnimal	*wi = new WrongCat();
	const WrongCat		*wc = new WrongCat();
	Dog					stackDog;
	const Animal		&ref = stackDog;

	std::cout << "<TYPE> " << j->getType() << "|" << i->getType() << std::endl;
	std::cout << "<S_ANIMAL> "; meta->makeSound();
	std::cout << "<S_DOG> "; j->makeSound();
	std::cout << "<S_CAT> "; i->makeSound();
	std::cout << "<S_REF> "; ref.makeSound();
	std::cout << "<S_WANIMAL> "; wmeta->makeSound();
	std::cout << "<S_WCAT_BASE> "; wi->makeSound();
	std::cout << "<S_WCAT_REAL> "; wc->makeSound();
	std::cout << "<DEL_DOG>" << std::endl;
	delete j;
	std::cout << "</DEL_DOG>" << std::endl;
	delete meta; delete i; delete wmeta; delete wi; delete wc;
	Dog a; Dog b(a); Cat c; Cat d; d = c;
	std::cout << "<COPY> " << b.getType() << "|" << d.getType() << std::endl;
	return 0;
}
EOF
if build ex00 "$TMP/t0.cpp" "$TMP/t0"; then
	"$TMP/t0" > "$TMP/o0"
	s(){ grep "^<$1> " "$TMP/o0" | sed "s/^<$1> //"; }
	eq "getType: Dog y Cat" "$(s TYPE)" "Dog|Cat"
	[ "$(s S_DOG)" != "$(s S_ANIMAL)" ] && [ "$(s S_CAT)" != "$(s S_ANIMAL)" ] && [ "$(s S_DOG)" != "$(s S_CAT)" ] \
		&& ok "Dog, Cat y Animal hacen sonidos distintos (via Animal*)" || ko "sonidos repetidos: $(s S_DOG) / $(s S_CAT) / $(s S_ANIMAL)"
	eq "polimorfismo por referencia" "$(s S_REF)" "$(s S_DOG)"
	eq "WrongCat via WrongAnimal* suena como WrongAnimal" "$(s S_WCAT_BASE)" "$(s S_WANIMAL)"
	[ "$(s S_WCAT_REAL)" != "$(s S_WANIMAL)" ] && ok "WrongCat via WrongCat* tiene su propio sonido" || ko "WrongCat no tiene sonido propio"
	sed -n '/<DEL_DOG>/,/<\/DEL_DOG>/p' "$TMP/o0" | grep -qi "dog" && ok "delete via Animal* llama al destructor de Dog" || ko "no se llama a ~Dog (falta virtual?)"
	eq "copia y asignacion conservan el tipo" "$(s COPY)" "Dog|Cat"
	MSGS=$(grep -iE "constructor|destructor" "$TMP/o0" | sort -u | wc -l)
	[ "$MSGS" -ge 8 ] && ok "mensajes de constructores/destructores distintos por clase ($MSGS)" || ko "pocos mensajes distintos ($MSGS)"
	vg "ex00 test" "$TMP/t0"
else ko "no compila el test de ex00"; head -5 "$TMP/e.log"; fi

########################################################################
sec "EX01 - Brain y copias profundas"
cat > "$TMP/t1.cpp" <<'EOF'
#include "Animal.hpp"
#include "Dog.hpp"
#include "Cat.hpp"
#include <iostream>
int main(void)
{
	const int		n = 10;
	const Animal	*animals[n];

	std::cout << "<ARRAY>" << std::endl;
	for (int k = 0; k < n; k++)
		animals[k] = (k < n / 2) ? (const Animal *)new Dog() : (const Animal *)new Cat();
	for (int k = 0; k < n; k++)
		delete animals[k];
	std::cout << "</ARRAY>" << std::endl;

	std::cout << "<SCOPE>" << std::endl;
	Dog basic;
	{
		Dog tmp = basic;
	}
	Cat cbasic;
	{
		Cat ctmp(cbasic);
	}
	Dog x;
	{
		Dog y;
		y = x;
	}
	Dog self;
	Dog &same = self;
	self = same;
	std::cout << "</SCOPE>" << std::endl;
	basic.makeSound();
	cbasic.makeSound();
	x.makeSound();
	return 0;
}
EOF
if build ex01 "$TMP/t1.cpp" "$TMP/t1"; then
	"$TMP/t1" > "$TMP/o1"; RC=$?
	eq "termina sin crash (copias destruidas antes que el original)" "$RC" "0"
	NB=$(sed -n '/<ARRAY>/,/<\/ARRAY>/p' "$TMP/o1" | grep -ci "brain.*constructor")
	ND=$(sed -n '/<ARRAY>/,/<\/ARRAY>/p' "$TMP/o1" | grep -ci "brain.*destructor")
	eq "array de 10: 10 Brain creados" "$NB" "10"
	eq "array de 10: 10 Brain destruidos (via Animal*)" "$ND" "10"
	vg "ex01 copias profundas y array" "$TMP/t1"
	if grep -q "setIdea" ex01/Dog.hpp && grep -q "getIdea" ex01/Dog.hpp; then
		cat > "$TMP/t1b.cpp" <<'EOF'
#include "Dog.hpp"
#include "Cat.hpp"
#include <iostream>
int main(void)
{
	Dog a;
	a.setIdea(0, "bone");
	Dog b(a);
	b.setIdea(0, "cat");
	std::cout << "<CC> " << a.getIdea(0) << "|" << b.getIdea(0) << std::endl;
	Cat c;
	Cat d;
	c.setIdea(5, "fish");
	d = c;
	d.setIdea(5, "mouse");
	std::cout << "<AS> " << c.getIdea(5) << "|" << d.getIdea(5) << std::endl;
	Dog e;
	e.setIdea(1, "kept");
	Dog f(e);
	std::cout << "<CP> " << f.getIdea(1) << std::endl;
	return 0;
}
EOF
		if build ex01 "$TMP/t1b.cpp" "$TMP/t1b"; then
			"$TMP/t1b" > "$TMP/o1b"
			eq "constructor de copia profundo (ideas independientes)" "$(grep '^<CC>' "$TMP/o1b" | cut -c6-)" "bone|cat"
			eq "operator= profundo (ideas independientes)" "$(grep '^<AS>' "$TMP/o1b" | cut -c6-)" "fish|mouse"
			eq "la copia conserva las ideas" "$(grep '^<CP>' "$TMP/o1b" | cut -c6-)" "kept"
			vg "ex01 ideas" "$TMP/t1b"
		else info "no compila el test de ideas (setIdea/getIdea con otra firma)"; fi
	else info "Dog no tiene setIdea/getIdea: solo se comprueba la copia profunda con valgrind"; fi
else ko "no compila el test de ex01"; head -5 "$TMP/e.log"; fi

########################################################################
sec "EX02 - Clase abstracta"
printf '#include "%s.hpp"\nint main(void) { %s a; (void)a; return 0; }\n' $ABASE $ABASE > "$TMP/t2a.cpp"
printf '#include "%s.hpp"\nint main(void) { %s *a = new %s(); delete a; return 0; }\n' $ABASE $ABASE $ABASE > "$TMP/t2b.cpp"
(cd ex02 && $CXX -I. -c "$TMP/t2a.cpp" -o "$TMP/x.o" 2>/dev/null) && ko "$ABASE a; compila (no es abstracta)" || ok "$ABASE a; no compila"
(cd ex02 && $CXX -I. -c "$TMP/t2b.cpp" -o "$TMP/x.o" 2>/dev/null) && ko "new $ABASE() compila (no es abstracta)" || ok "new $ABASE() no compila"
cat > "$TMP/t2.cpp" <<EOF
#include "$ABASE.hpp"
#include "Dog.hpp"
#include "Cat.hpp"
#include <iostream>
int main(void)
{
	const $ABASE	*j = new Dog();
	const $ABASE	*i = new Cat();
	Dog				d;
	const $ABASE	&r = d;
	std::cout << "<S> "; j->makeSound();
	std::cout << "<S> "; i->makeSound();
	std::cout << "<S> "; r.makeSound();
	delete j;
	delete i;
	Dog c(d);
	{ Cat t; Cat u(t); u = t; }
	return 0;
}
EOF
if build ex02 "$TMP/t2.cpp" "$TMP/t2"; then
	"$TMP/t2" > "$TMP/o2"
	[ "$(grep -c '^<S> ..*' "$TMP/o2")" -eq 3 ] && ok "Dog y Cat funcionan via $ABASE* y $ABASE&" || ko "makeSound no funciona via la base"
	vg "ex02 test" "$TMP/t2"
else ko "no compila el test de ex02"; head -5 "$TMP/e.log"; fi

########################################################################
sec "EX03 - Interface & recap"
sub "main exacto del subject (clang++ -W -Wall -Werror *.cpp)"
mkdir -p "$TMP/subj" && cp ex03/*.hpp ex03/*.cpp "$TMP/subj/" && rm -f "$TMP/subj/main.cpp"
cat > "$TMP/subj/main.cpp" <<'EOF'
#include "MateriaSource.hpp"
#include "Character.hpp"
#include "Ice.hpp"
#include "Cure.hpp"
int main()
{
	IMateriaSource* src = new MateriaSource();
	src->learnMateria(new Ice());
	src->learnMateria(new Cure());
	ICharacter* me = new Character("me");
	AMateria* tmp;
	tmp = src->createMateria("ice");
	me->equip(tmp);
	tmp = src->createMateria("cure");
	me->equip(tmp);
	ICharacter* bob = new Character("bob");
	me->use(0, *bob);
	me->use(1, *bob);
	delete bob;
	delete me;
	delete src;
	return 0;
}
EOF
CC3=c++; command -v clang++ >/dev/null && CC3=clang++
if (cd "$TMP/subj" && $CC3 -W -Wall -Werror -std=c++98 *.cpp -o a.out 2>"$TMP/e.log"); then
	OUT=$("$TMP/subj/a.out" | cat -e)
	eq "salida exacta del subject" "$OUT" "* shoots an ice bolt at bob *\$
* heals bob's wounds *\$"
	vg "main del subject" "$TMP/subj/a.out"
else ko "el main del subject no compila"; head -5 "$TMP/e.log"; fi

sub "Tests extra"
cat > "$TMP/t3.cpp" <<'EOF'
#include "AMateria.hpp"
#include "Ice.hpp"
#include "Cure.hpp"
#include "Character.hpp"
#include "MateriaSource.hpp"
#include <iostream>
int main(void)
{
	Ice			ice;
	Cure		cure;
	Character	t("target");
	AMateria	*cl = ice.clone();

	std::cout << "<TYPES> " << ice.getType() << "|" << cure.getType() << "|" << cl->getType() << std::endl;
	std::cout << "<CLONE_NEW> " << (cl != &ice) << std::endl;
	std::cout << "<USE> "; cl->use(t);
	std::cout << "<USE> "; cure.use(t);
	delete cl;

	IMateriaSource *src = new MateriaSource();
	src->learnMateria(new Ice());
	src->learnMateria(new Cure());
	AMateria *u = src->createMateria("fire");
	std::cout << "<UNKNOWN> " << (u == 0) << std::endl;
	AMateria *m1 = src->createMateria("ice");
	AMateria *m2 = src->createMateria("ice");
	std::cout << "<DISTINCT> " << (m1 != m2) << std::endl;
	delete m1;
	delete m2;

	Character	*me = new Character("me");
	AMateria	*extra = src->createMateria("cure");
	for (int k = 0; k < 4; k++)
		me->equip(src->createMateria(k % 2 ? "cure" : "ice"));
	me->equip(extra);
	std::cout << "<FULL>" << std::endl;
	me->use(3, t);
	std::cout << "<BAD_IDX>" << std::endl;
	me->use(4, t);
	me->use(-1, t);
	me->unequip(7);
	me->unequip(-2);
	me->equip(0);
	std::cout << "</BAD_IDX>" << std::endl;
	me->unequip(0);
	std::cout << "<AFTER_UNEQUIP>" << std::endl;
	me->use(0, t);
	std::cout << "</AFTER_UNEQUIP>" << std::endl;
	delete extra;

	Character	*copy = new Character(*me);
	std::cout << "<COPY_NAME> " << copy->getName() << std::endl;
	std::cout << "<COPY_USE> "; copy->use(1, t);
	delete copy;
	std::cout << "<ORIG_AFTER_COPY_DELETED> "; me->use(1, t);

	Character	assigned("assigned");
	assigned.equip(src->createMateria("ice"));
	assigned.equip(src->createMateria("ice"));
	assigned = *me;
	{
		Character	tmp("tmp");
		tmp = assigned;
	}
	std::cout << "<ASSIGNED_USE> "; assigned.use(1, t);

	MateriaSource	*s2 = new MateriaSource(*(MateriaSource *)src);
	delete src;
	AMateria *fromCopy = s2->createMateria("cure");
	std::cout << "<SOURCE_COPY> " << (fromCopy ? fromCopy->getType() : "0") << std::endl;
	delete fromCopy;
	delete s2;

	ICharacter *ic = me;
	std::cout << "<ICHAR> " << ic->getName() << std::endl;
	delete ic;
	return 0;
}
EOF
if build ex03 "$TMP/t3.cpp" "$TMP/t3"; then
	"$TMP/t3" > "$TMP/o3"; RC=$?
	s(){ grep "^<$1> " "$TMP/o3" | sed "s/^<$1> //"; }
	eq "termina sin crash" "$RC" "0"
	eq "tipos ice/cure y clone del mismo tipo" "$(s TYPES)" "ice|cure|ice"
	eq "clone devuelve un objeto nuevo" "$(s CLONE_NEW)" "1"
	eq "mensajes de use" "$(grep '^<USE> ' "$TMP/o3" | sed 's/^<USE> //' | tr '\n' '|')" "* shoots an ice bolt at target *|* heals target's wounds *|"
	eq "createMateria de tipo desconocido devuelve 0" "$(s UNKNOWN)" "1"
	eq "createMateria devuelve copias distintas" "$(s DISTINCT)" "1"
	eq "slot 3 usable con inventario lleno" "$(sed -n '/<FULL>/,/<BAD_IDX>/p' "$TMP/o3" | grep -c 'heals target')" "1"
	eq "indices invalidos no hacen nada" "$(sed -n '/<BAD_IDX>/,/<\/BAD_IDX>/p' "$TMP/o3" | grep -c '\*')" "0"
	eq "unequip vacia el slot" "$(sed -n '/<AFTER_UNEQUIP>/,/<\/AFTER_UNEQUIP>/p' "$TMP/o3" | grep -c '\*')" "0"
	eq "copia de Character conserva el nombre" "$(s COPY_NAME)" "me"
	eq "la copia puede usar sus materias" "$(s COPY_USE)" "* heals target's wounds *"
	eq "el original sigue funcionando tras borrar la copia (deep)" "$(s ORIG_AFTER_COPY_DELETED)" "* heals target's wounds *"
	eq "operator= profundo" "$(s ASSIGNED_USE)" "* heals target's wounds *"
	eq "copia de MateriaSource" "$(s SOURCE_COPY)" "cure"
	eq "uso a traves de ICharacter*" "$(s ICHAR)" "me"
	vg "ex03 tests extra" "$TMP/t3"
	info "si valgrind da fugas aqui, revisa que unequip guarde la materia en algun sitio (suelo) y se libere al final"
else ko "no compila el test de ex03"; head -8 "$TMP/e.log"; fi
cat > "$TMP/t3b.cpp" <<'EOF'
#include "MateriaSource.hpp"
#include "Ice.hpp"
int main(void)
{
	MateriaSource src;
	for (int k = 0; k < 6; k++)
		src.learnMateria(new Ice());
	src.learnMateria(0);
	return 0;
}
EOF
if build ex03 "$TMP/t3b.cpp" "$TMP/t3b"; then
	vg "learnMateria mas de 4 veces y NULL" "$TMP/t3b"
fi

########################################################################
sec "TUS MAINS + VALGRIND"
for d in ex00 ex01 ex02 ex03; do
	B=$(bin $d)
	(cd $d && ./$B >/dev/null 2>&1) && ok "$d: ./$B termina bien" || ko "$d: ./$B falla"
	vg "$d main" ./$d/$B
done

########################################################################
sec "LIMPIEZA"
for d in ex00 ex01 ex02 ex03; do make -s -C $d fclean; done
rm -rf "$TMP"
LEFT=$(find ex0* -name "*.o" -o -type f -perm -u+x)
[ -z "$LEFT" ] && ok "sin .o ni binarios" || { ko "queda:"; echo "$LEFT"; }
git status --short 2>/dev/null
echo
echo "================================================"
echo "  TOTAL:  OK=$PASS   KO=$FAIL"
echo "================================================"
