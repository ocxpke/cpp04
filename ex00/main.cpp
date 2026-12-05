#include "Animal.hpp"
#include "Dog.hpp"
#include "Cat.hpp"
#include "WrongAnimal.hpp"
#include "WrongCat.hpp"
#include <iostream>

static void	subjectTest(void)
{
	const Animal	*meta = new Animal();
	const Animal	*j = new Dog();
	const Animal	*i = new Cat();

	std::cout << j->getType() << " " << std::endl;
	std::cout << i->getType() << " " << std::endl;
	i->makeSound();
	j->makeSound();
	meta->makeSound();
	delete meta;
	delete j;
	delete i;
}

static void	wrongTest(void)
{
	const WrongAnimal	*meta = new WrongAnimal();
	const WrongAnimal	*i = new WrongCat();
	const WrongCat		*real = new WrongCat();

	std::cout << i->getType() << " " << std::endl;
	std::cout << "WrongCat through a WrongAnimal pointer: ";
	i->makeSound();
	std::cout << "WrongCat through a WrongCat pointer: ";
	real->makeSound();
	std::cout << "WrongAnimal: ";
	meta->makeSound();
	delete meta;
	delete i;
	delete real;
}

static void	stackAndCopyTest(void)
{
	Dog		dog;
	Cat		cat;
	Dog		dogCopy(dog);
	Cat		catAssigned;

	catAssigned = cat;
	std::cout << dog.getType() << ": ";
	dog.makeSound();
	std::cout << cat.getType() << ": ";
	cat.makeSound();
	std::cout << dogCopy.getType() << " (copy): ";
	dogCopy.makeSound();
	std::cout << catAssigned.getType() << " (assigned): ";
	catAssigned.makeSound();
}

static void	referenceTest(void)
{
	Dog				dog;
	const Animal	&ref = dog;

	std::cout << "Dog through an Animal reference: ";
	ref.makeSound();
}

static void	arrayTest(void)
{
	const Animal	*animals[4];

	animals[0] = new Dog();
	animals[1] = new Cat();
	animals[2] = new Animal();
	animals[3] = new Dog();
	for (int k = 0; k < 4; k++)
	{
		std::cout << animals[k]->getType() << ": ";
		animals[k]->makeSound();
	}
	for (int k = 0; k < 4; k++)
		delete animals[k];
}

int	main(void)
{
	std::cout << "===== Subject test =====" << std::endl;
	subjectTest();
	std::cout << std::endl << "===== Wrong classes (no virtual) =====" << std::endl;
	wrongTest();
	std::cout << std::endl << "===== Stack objects and copies =====" << std::endl;
	stackAndCopyTest();
	std::cout << std::endl << "===== Polymorphism with references =====" << std::endl;
	referenceTest();
	std::cout << std::endl << "===== Array of Animal pointers =====" << std::endl;
	arrayTest();
	return (0);
}
