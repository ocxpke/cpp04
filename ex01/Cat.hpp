#ifndef CAT_HPP
# define CAT_HPP

# include <string>
# include "Animal.hpp"
# include "Brain.hpp"

class Cat : public Animal
{
public:
	Cat(void);
	Cat(const Cat &other);
	Cat	&operator=(const Cat &other);
	~Cat(void);

	void				makeSound(void) const;
	void				setIdea(int index, const std::string &idea);
	const std::string	&getIdea(int index) const;
	const Brain			*getBrain(void) const;

private:
	Brain	*_brain;
};

#endif
