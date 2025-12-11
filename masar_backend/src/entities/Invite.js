// src/entities/Invite.js
const { EntitySchema } = require('typeorm');

const Invite = new EntitySchema({
  name: 'Invite',
  tableName: 'invites',
  columns: {
    id:         { primary: true, type: 'uuid', generated: 'uuid' },
    email:      { type: 'varchar' },
    role:       { type: 'varchar', default: 'coach' },   // coach | admin
    token:      { type: 'varchar', unique: true },
    used:       { type: 'boolean', default: false },
    usedAt:     { type: 'timestamptz', nullable: true },
    expiresAt:  { type: 'timestamptz', nullable: true },
    createdAt:  { type: 'timestamptz', createDate: true },
  },
  relations: {
    invitedBy: {
      type: 'many-to-one',
      target: 'User',
      eager: true,
      nullable: true,
      onDelete: 'SET NULL',
    },
  },
});

module.exports = Invite;
