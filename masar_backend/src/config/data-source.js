const { DataSource } = require('typeorm');
const { env } = require('./env');

const User = require('../entities/User');
const SubscriptionPlan = require('../entities/SubscriptionPlan');
const Subscription = require('../entities/Subscription');
const Payment = require('../entities/Payment');
const PasswordReset = require('../entities/PasswordReset'); // <-- أضفها
const OtpCode = require('../entities/OtpCode'); // <-- جديد
const Profile =require('../entities/Profile');
const ClientPlan =require('../entities/ClientPlan');
const Meal = require('../entities/Meal');
const Workout = require('../entities/Workout');
const CoachPlan = require('../entities/CoachPlan');
const CoachPlanItem = require('../entities/CoachPlanItem');
const PushToken = require('../entities/PushToken');
const DeviceToken = require('../entities/DeviceToken');
const WorkoutLog = require("../entities/WorkoutLog") ;
const WheightLog = require("../entities/WeightLog");
const UserPlan = require("../entities/UserPlan");
const Invite = require("../entities/Invite");
const WeightEntry = require('../entities/WeightEntry');

const AppDataSource = new DataSource({
  type: 'postgres',
  url: process.env.DATABASE_URL || `postgres://${env.db.user}:${env.db.pass}@${env.db.host}:${env.db.port}/${env.db.name}`,
  entities: [User, SubscriptionPlan, Subscription, Payment, PasswordReset,OtpCode,Profile,ClientPlan, Meal,Workout,CoachPlan,CoachPlanItem,WheightLog,UserPlan,Invite,
    PushToken,WorkoutLog,DeviceToken,WeightEntry,], // <-- هنا أيضاً
  synchronize: true,
  logging: env.isDev,
  ssl: false
});

module.exports = { AppDataSource };
