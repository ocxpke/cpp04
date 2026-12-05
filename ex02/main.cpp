#include "Animal.hpp"
#include "Dog.hpp"
#include "Cat.hpp"
#include "WrongAnimal.hpp"
#include "WrongCat.hpp"
#include <iostream>

static void	title(const std::string &text)
{
	std::cout << std::endl << "===== " << text << " =====" << std::endl;
}

static void	subjectTest(void)
{
	const Animal	*j = new Dog();
	const Animal	*i = new Cat();

	delete j;
	delete i;
}

static void	arrayTest(void)
{
	const int		size = 6;
	const Animal	*animals[size];

	for (int k = 0; k < size; k++)
	{
		if (k < size / 2)
			animals[k] = new Dog();
		else
			animals[k] = new Cat();
	}
	std::cout << "--- sounds" << std::endl;
	for (int k = 0; k < size; k++)
	{
		std::cout << animals[k]->getType() << ": ";
		animals[k]->makeSound();
	}
	std::cout << "--- deleting as Animal" << std::endl;
	for (int k = 0; k < size; k++)
		delete animals[k];
}

static void	deepCopyConstructorTest(void)
{
	Dog	original;

	original.setIdea(0, "Chase the cat");
	original.setIdea(1, "Eat");
	Dog	copy(original);

	copy.setIdea(0, "Sleep");
	std::cout << "original idea 0: " << original.getIdea(0) << std::endl;
	std::cout << "copy idea 0:     " << copy.getIdea(0) << std::endl;
	std::cout << "copy idea 1:     " << copy.getIdea(1) << " (copied)" << std::endl;
	std::cout << "original brain: " << original.getBrain() << std::endl;
	std::cout << "copy brain:     " << copy.getBrain() << std::endl;
	if (original.getBrain() != copy.getBrain() && original.getIdea(0) != copy.getIdea(0))
		std::cout << "=> deep copy OK" << std::endl;
	else
		std::cout << "=> SHALLOW COPY" << std::endl;
}

static void	deepCopyAssignmentTest(void)
{
	Cat	original;
	Cat	assigned;

	original.setIdea(0, "Ignore the human");
	assigned = original;
	assigned.setIdea(0, "Knock things off the table");
	std::cout << "original idea 0: " << original.getIdea(0) << std::endl;
	std::cout << "assigned idea 0: " << assigned.getIdea(0) << std::endl;
	std::cout << "original brain: " << original.getBrain() << std::endl;
	std::cout << "assigned brain: " << assigned.getBrain() << std::endl;
	if (original.getBrain() != assigned.getBrain() && original.getIdea(0) != assigned.getIdea(0))
		std::cout << "=> deep copy OK" << std::endl;
	else
		std::cout << "=> SHALLOW COPY" << std::endl;
}

static void	scopeTest(void)
{
	Dog	basic;

	basic.setIdea(0, "Survive the copy");
	{
		Dog	tmp = basic;

		std::cout << "tmp idea 0: " << tmp.getIdea(0) << std::endl;
	}
	std::cout << "basic idea 0 after tmp is destroyed: " << basic.getIdea(0) << std::endl;
}

static void	selfAssignmentTest(void)
{
	Dog	dog;
	Dog	&same = dog;

	dog.setIdea(0, "I am still here");
	dog = same;
	std::cout << "after self assignment: " << dog.getIdea(0) << std::endl;
}

static void	ideasLimitsTest(void)
{
	Cat	cat;

	cat.setIdea(99, "Last idea");
	cat.setIdea(100, "Out of range");
	cat.setIdea(-1, "Negative");
	std::cout << "idea 99:  " << cat.getIdea(99) << std::endl;
	std::cout << "idea 100: '" << cat.getIdea(100) << "'" << std::endl;
	std::cout << "idea -1:  '" << cat.getIdea(-1) << "'" << std::endl;
}

static void	abstractTest(void)
{
	// const Animal	*meta = new Animal();
	// Animal			animal;
	// Both lines would not compile: Animal is abstract
	const Animal	*dog = new Dog();
	const Animal	*cat = new Cat();
	Dog				stackDog;
	const Animal	&ref = stackDog;

	std::cout << "Dog through Animal pointer: ";
	dog->makeSound();
	std::cout << "Cat through Animal pointer: ";
	cat->makeSound();
	std::cout << "Dog through Animal reference: ";
	ref.makeSound();
	delete dog;
	delete cat;
}

int	main(void)
{
	title("Animal is abstract");
	abstractTest();
	title("Subject test");
	subjectTest();
	title("Array of Animals (half Dogs, half Cats)");
	arrayTest();
	title("Deep copy (copy constructor)");
	deepCopyConstructorTest();
	title("Deep copy (assignment operator)");
	deepCopyAssignmentTest();
	title("Copy destroyed before the original");
	scopeTest();
	title("Self assignment");
	selfAssignmentTest();
	title("Ideas out of range");
	ideasLimitsTest();
	title("End of main");
	return (0);
}
