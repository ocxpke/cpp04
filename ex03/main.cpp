#include "AMateria.hpp"
#include "Ice.hpp"
#include "Cure.hpp"
#include "ICharacter.hpp"
#include "Character.hpp"
#include "IMateriaSource.hpp"
#include "MateriaSource.hpp"
#include <iostream>

static void	title(const std::string &text)
{
	std::cout << std::endl << "===== " << text << " =====" << std::endl;
}

static void	showInventory(const Character &c)
{
	std::cout << c.getName() << ": [";
	for (int i = 0; i < 4; i++)
	{
		if (c.getMateria(i))
			std::cout << c.getMateria(i)->getType();
		else
			std::cout << "empty";
		if (i < 3)
			std::cout << ", ";
	}
	std::cout << "]" << std::endl;
}

static void	subjectTest(void)
{
	IMateriaSource	*src = new MateriaSource();
	src->learnMateria(new Ice());
	src->learnMateria(new Cure());

	ICharacter		*me = new Character("me");
	AMateria		*tmp;
	tmp = src->createMateria("ice");
	me->equip(tmp);
	tmp = src->createMateria("cure");
	me->equip(tmp);

	ICharacter		*bob = new Character("bob");
	me->use(0, *bob);
	me->use(1, *bob);

	delete bob;
	delete me;
	delete src;
}

static void	materiaTest(void)
{
	Ice			ice;
	Cure		cure;
	AMateria	*clone = ice.clone();
	Character	target("target");

	std::cout << "ice type: " << ice.getType() << std::endl;
	std::cout << "cure type: " << cure.getType() << std::endl;
	std::cout << "clone type: " << clone->getType() << std::endl;
	std::cout << "clone is a different object: "
			  << (clone != &ice ? "yes" : "no") << std::endl;
	clone->use(target);
	cure.use(target);
	delete clone;
}

static void	sourceTest(void)
{
	MateriaSource	src;
	AMateria		*m;

	src.learnMateria(new Ice());
	src.learnMateria(new Cure());
	src.learnMateria(new Ice());
	src.learnMateria(new Cure());
	src.learnMateria(new Ice());
	src.learnMateria(NULL);
	m = src.createMateria("fire");
	std::cout << "createMateria(\"fire\"): " << (m ? "created" : "0") << std::endl;
	m = src.createMateria("cure");
	std::cout << "createMateria(\"cure\"): " << (m ? m->getType() : "0") << std::endl;
	delete m;

	MateriaSource	copy(src);
	m = copy.createMateria("ice");
	std::cout << "copy of the source creates: " << (m ? m->getType() : "0") << std::endl;
	delete m;
}

static void	inventoryTest(void)
{
	Character	alice("alice");
	Character	bob("bob");
	AMateria	*extra = new Ice();
	AMateria	*dropped;

	alice.equip(new Ice());
	alice.equip(new Cure());
	alice.equip(new Ice());
	alice.equip(new Cure());
	showInventory(alice);
	alice.equip(extra);
	std::cout << "after equipping a 5th materia: ";
	showInventory(alice);
	delete extra;
	alice.equip(NULL);

	dropped = const_cast<AMateria *>(alice.getMateria(1));
	alice.unequip(1);
	std::cout << "after unequip(1): ";
	showInventory(alice);
	alice.use(1, bob);
	alice.unequip(1);
	alice.unequip(-1);
	alice.unequip(4);
	alice.use(-1, bob);
	alice.use(42, bob);
	std::cout << "invalid indexes: nothing happened" << std::endl;

	alice.equip(dropped);
	std::cout << "picked the dropped materia up again: ";
	showInventory(alice);
	alice.use(1, bob);
	alice.use(3, bob);
}

static void	deepCopyTest(void)
{
	Character	original("original");
	Character	target("target");

	original.equip(new Ice());
	original.equip(new Cure());

	Character	copy(original);

	std::cout << "copy constructor:" << std::endl;
	showInventory(original);
	showInventory(copy);
	std::cout << "same materia objects? "
			  << (original.getMateria(0) == copy.getMateria(0) ? "yes (SHALLOW)" : "no (deep)")
			  << std::endl;
	copy.unequip(0);
	std::cout << "after copy.unequip(0):" << std::endl;
	showInventory(original);
	showInventory(copy);
	original.use(0, target);

	Character	assigned("assigned");

	assigned.equip(new Cure());
	assigned.equip(new Cure());
	assigned.equip(new Cure());
	assigned = original;
	std::cout << "assignment (old materias of assigned are deleted):" << std::endl;
	showInventory(assigned);
	std::cout << "same materia objects? "
			  << (original.getMateria(1) == assigned.getMateria(1) ? "yes (SHALLOW)" : "no (deep)")
			  << std::endl;
	Character	&same = assigned;

	assigned = same;
	std::cout << "after self assignment: ";
	showInventory(assigned);
}

static void	interfaceTest(void)
{
	IMateriaSource	*src = new MateriaSource();
	ICharacter		*hero = new Character("hero");
	ICharacter		*enemy = new Character("enemy");

	src->learnMateria(new Ice());
	src->learnMateria(new Cure());
	hero->equip(src->createMateria("ice"));
	hero->equip(src->createMateria("cure"));
	hero->equip(src->createMateria("unknown"));
	hero->use(0, *enemy);
	hero->use(1, *hero);
	hero->use(2, *enemy);
	std::cout << "name through ICharacter: " << enemy->getName() << std::endl;
	delete hero;
	delete enemy;
	delete src;
}

int	main(void)
{
	subjectTest();
	title("Ice and Cure");
	materiaTest();
	title("MateriaSource");
	sourceTest();
	title("Inventory: full, unequip, invalid indexes");
	inventoryTest();
	title("Deep copies of Character");
	deepCopyTest();
	title("Everything through the interfaces");
	interfaceTest();
	return (0);
}
