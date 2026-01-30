export const SkeletonRow: React.FC = () => {
  return (
    <tr className="animate-pulse text-white">
      <td className="px-6 py-4">
        <div className="w-10 h-10 bg-gray-700 rounded-full" />
      </td>
      <td className="px-6 py-4">
        <div className="h-4 w-24 bg-gray-700 rounded" />
      </td>
      <td className="px-6 py-4">
        <div className="h-4 w-40 bg-gray-700 rounded" />
      </td>
      <td className="px-6 py-4">
        <div className="h-4 w-12 bg-gray-700 rounded" />
      </td>
      <td className="px-6 py-4">
        <div className="h-4 w-12 bg-gray-700 rounded" />
      </td>
        <td className="px-6 py-4">
        <div className="h-4 w-12 bg-gray-700 rounded" />
      </td>
    </tr>
  );
};
