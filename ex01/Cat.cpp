#include "Cat.hpp"
#include <iostream>

Cat::Cat(void) : Animal(), _brain(new Brain())
{
	type = "Cat";
	std::cout << "Cat default constructor called" << std::endl;
}

Cat::Cat(const Cat &other) : Animal(other), _brain(new Brain(*other._brain))
{
	std::cout << "Cat copy constructor called" << std::endl;
}

Cat	&Cat::operator=(const Cat &other)
{
	std::cout << "Cat copy assignment operator called" << std::endl;
	if (this != &other)
	{
		Animal::operator=(other);
		*_brain = *other._brain;
	}
	return (*this);
}

Cat::~Cat(void)
{
	std::cout << "Cat destructor called" << std::endl;
	delete _brain;
}

void	Cat::makeSound(void) const
{
	std::cout << "Meow!" << std::endl;
}

void	Cat::setIdea(int index, const std::string &idea)
{
	_brain->setIdea(index, idea);
}

const std::string	&Cat::getIdea(int index) const
{
	return (_brain->getIdea(index));
}

const Brain	*Cat::getBrain(void) const
{
	return (_brain);
}
