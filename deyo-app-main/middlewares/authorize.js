
const allowRoles = (...allowedRoles) => {
  return (req, res, next) => {
    if (!req.user || !allowedRoles.some(r => req.user.role.includes(r))) {
      return res.status(403).json({ message: "Access denied" });
    }
    next();
  };
}

export default allowRoles;