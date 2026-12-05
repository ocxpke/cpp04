#ifndef MATERIASOURCE_HPP
# define MATERIASOURCE_HPP

# include <string>
# include "IMateriaSource.hpp"

class MateriaSource : public IMateriaSource
{
public:
	MateriaSource(void);
	MateriaSource(const MateriaSource &other);
	MateriaSource	&operator=(const MateriaSource &other);
	~MateriaSource(void);

	void		learnMateria(AMateria *m);
	AMateria	*createMateria(std::string const &type);

private:
	static const int	_slots = 4;

	AMateria	*_templates[_slots];

	void	_clear(void);
};

#endif
