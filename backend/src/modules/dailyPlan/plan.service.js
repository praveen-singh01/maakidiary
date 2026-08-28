import { Activity } from "../activities/activity.model.js";
import { ageInMonths } from "../children/child.model.js";

const CATEGORIES = ["feeding", "brain", "play", "sleep", "health", "bonding"];

const FALLBACK_TITLES = {
  feeding: { title: "Feeding", subtitle: "Follow today’s feeding guidance" },
  brain: { title: "Brain activity", subtitle: "10-min cognitive play" },
  play: { title: "Play time", subtitle: "5-min playful interaction" },
  sleep: { title: "Sleep routine", subtitle: "Age-appropriate wind-down" },
  health: { title: "Health check-in", subtitle: "Quick wellness reminder" },
  bonding: { title: "Bonding", subtitle: "5-min parent-baby connection" },
};

export async function buildTasksForChild(child, dateStr) {
  const months = ageInMonths(child.dob);
  const tasks = [];

  for (const category of CATEGORIES) {
    const activity = await Activity.findOne({
      category,
      ageMinMonths: { $lte: months },
      ageMaxMonths: { $gte: months },
    }).sort({ premium: 1, createdAt: 1 });

    const fallback = FALLBACK_TITLES[category];
    tasks.push({
      taskId: `${dateStr}-${category}`,
      category,
      title: activity?.title || fallback.title,
      subtitle: activity
        ? `${activity.durationMins} mins · ${activity.whyItMatters.slice(0, 60)}`
        : fallback.subtitle,
      activityId: activity?._id || null,
      status: "pending",
      completedAt: null,
    });
  }
  return tasks;
}
