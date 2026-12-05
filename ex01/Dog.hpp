#ifndef DOG_HPP
# define DOG_HPP

# include <string>
# include "Animal.hpp"
# include "Brain.hpp"

class Dog : public Animal
{
public:
	Dog(void);
	Dog(const Dog &other);
	Dog	&operator=(const Dog &other);
	~Dog(void);

	void				makeSound(void) const;
	void				setIdea(int index, const std::string &idea);
	const std::string	&getIdea(int index) const;
	const Brain			*getBrain(void) const;

private:
	Brain	*_brain;
};

#endif
