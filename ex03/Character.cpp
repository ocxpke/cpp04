#include "Character.hpp"
#include <cstddef>

Character::Character(void)
	: _name("Default"), _floor(NULL), _floorSize(0), _floorCapacity(0)
{
	for (int i = 0; i < _slots; i++)
		_inventory[i] = NULL;
}

Character::Character(std::string const &name)
	: _name(name), _floor(NULL), _floorSize(0), _floorCapacity(0)
{
	for (int i = 0; i < _slots; i++)
		_inventory[i] = NULL;
}

Character::Character(const Character &other)
	: _name(other._name), _floor(NULL), _floorSize(0), _floorCapacity(0)
{
	for (int i = 0; i < _slots; i++)
	{
		if (other._inventory[i])
			_inventory[i] = other._inventory[i]->clone();
		else
			_inventory[i] = NULL;
	}
}

Character	&Character::operator=(const Character &other)
{
	if (this != &other)
	{
		_name = other._name;
		_clearInventory();
		for (int i = 0; i < _slots; i++)
		{
			if (other._inventory[i])
				_inventory[i] = other._inventory[i]->clone();
		}
	}
	return (*this);
}

Character::~Character(void)
{
	_clearInventory();
	for (int i = 0; i < _floorSize; i++)
		delete _floor[i];
	delete[] _floor;
}

std::string const	&Character::getName(void) const
{
	return (_name);
}

void	Character::equip(AMateria *m)
{
	if (m == NULL)
		return ;
	for (int i = 0; i < _slots; i++)
	{
		if (_inventory[i] == m)
			return ;
	}
	for (int i = 0; i < _slots; i++)
	{
		if (_inventory[i] == NULL)
		{
			_pickUpFromFloor(m);
			_inventory[i] = m;
			return ;
		}
	}
}

void	Character::unequip(int idx)
{
	if (idx < 0 || idx >= _slots || _inventory[idx] == NULL)
		return ;
	_dropOnFloor(_inventory[idx]);
	_inventory[idx] = NULL;
}

void	Character::use(int idx, ICharacter &target)
{
	if (idx < 0 || idx >= _slots || _inventory[idx] == NULL)
		return ;
	_inventory[idx]->use(target);
}

AMateria const	*Character::getMateria(int idx) const
{
	if (idx < 0 || idx >= _slots)
		return (NULL);
	return (_inventory[idx]);
}

void	Character::_clearInventory(void)
{
	for (int i = 0; i < _slots; i++)
	{
		delete _inventory[i];
		_inventory[i] = NULL;
	}
}

void	Character::_dropOnFloor(AMateria *m)
{
	AMateria	**bigger;

	if (_floorSize == _floorCapacity)
	{
		_floorCapacity = (_floorCapacity == 0) ? 4 : _floorCapacity * 2;
		bigger = new AMateria*[_floorCapacity];
		for (int i = 0; i < _floorSize; i++)
			bigger[i] = _floor[i];
		delete[] _floor;
		_floor = bigger;
	}
	_floor[_floorSize] = m;
	_floorSize++;
}

void	Character::_pickUpFromFloor(AMateria *m)
{
	for (int i = 0; i < _floorSize; i++)
	{
		if (_floor[i] == m)
		{
			_floor[i] = _floor[_floorSize - 1];
			_floorSize--;
			return ;
		}
	}
}
