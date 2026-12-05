#ifndef CHARACTER_HPP
# define CHARACTER_HPP

# include <string>
# include "ICharacter.hpp"

class Character : public ICharacter
{
public:
	Character(void);
	Character(std::string const &name);
	Character(const Character &other);
	Character	&operator=(const Character &other);
	~Character(void);

	std::string const	&getName(void) const;
	void				equip(AMateria *m);
	void				unequip(int idx);
	void				use(int idx, ICharacter &target);

	AMateria const		*getMateria(int idx) const;

private:
	static const int	_slots = 4;

	std::string	_name;
	AMateria	*_inventory[_slots];
	AMateria	**_floor;
	int			_floorSize;
	int			_floorCapacity;

	void	_clearInventory(void);
	void	_dropOnFloor(AMateria *m);
	void	_pickUpFromFloor(AMateria *m);
};

#endif
