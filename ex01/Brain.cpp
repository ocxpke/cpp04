#include "Brain.hpp"
#include <iostream>

Brain::Brain(void)
{
	std::cout << "Brain default constructor called" << std::endl;
}

Brain::Brain(const Brain &other)
{
	std::cout << "Brain copy constructor called" << std::endl;
	*this = other;
}

Brain	&Brain::operator=(const Brain &other)
{
	std::cout << "Brain copy assignment operator called" << std::endl;
	if (this != &other)
	{
		for (int i = 0; i < _nbIdeas; i++)
			ideas[i] = other.ideas[i];
	}
	return (*this);
}

Brain::~Brain(void)
{
	std::cout << "Brain destructor called" << std::endl;
}

void	Brain::setIdea(int index, const std::string &idea)
{
	if (index >= 0 && index < _nbIdeas)
		ideas[index] = idea;
}

const std::string	&Brain::getIdea(int index) const
{
	static const std::string	empty;

	if (index < 0 || index >= _nbIdeas)
		return (empty);
	return (ideas[index]);
}
