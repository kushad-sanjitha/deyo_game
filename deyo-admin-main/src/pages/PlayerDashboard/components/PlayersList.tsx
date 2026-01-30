import React from "react";
import {
  useReactTable,
  getCoreRowModel,
  getFilteredRowModel,
  getPaginationRowModel,
  flexRender,
  ColumnDef,
} from "@tanstack/react-table";
import { Input } from "antd";
import { BsSearch } from "react-icons/bs";
import { useGetPlayers } from "../api/query";
import { FaUserCircle } from "react-icons/fa";
import {
  FiChevronsLeft,
  FiChevronLeft,
  FiChevronRight,
  FiChevronsRight,
} from "react-icons/fi";
import { SkeletonRow } from "./skeleton";
import { getDiff } from "../helpers";

interface Player {
  _id: string;
  name: string;
  email: string;
  roles: string[];
  fluttermoji: string | null;
  currentLevel: {
    _id: string;
    game: string;
    level: number;
    config: {
      totalRounds: number;
      gridSize: number;
      timeLimit: number;
      // relisteningAllowed: number;
      score: number;
      backgroundImage: string;
    };
  } | null;
  currentScore: number;
  totalScore: number;
  currentRound: number;
  profilePicture: string | null;
  createdAt?: string;
  updatedAt?: string;
  __v?: number;
}

const PlayersList: React.FC = () => {
  const { data, isLoading } = useGetPlayers();
  const players = data?.data || [];

  const [globalFilter, setGlobalFilter] = React.useState("");

  const columns = React.useMemo<ColumnDef<Player>[]>(
    () => [
      {
        accessorKey: "profilePicture",
        header: "Avatar",
        cell: (info) => {
          const src = info.getValue() as string;
          return src ? (
            <img
              src={src}
              alt="avatar"
              className="w-10 h-10 rounded-full object-cover"
            />
          ) : (
            <FaUserCircle className="w-10 h-10 text-gray-400" />
          );
        },
      },
      {
        accessorKey: "name",
        header: "Name",
      },
      {
        accessorKey: "email",
        header: "Email",
      },
      {
        accessorKey: "totalScore",
        header: "Total Score",
      },
      {
        accessorKey: "currentRound",
        header: "Current Round",
      },
      {
        accessorKey: "updatedAt",
        header: "Last Active",
        cell: (info) => getDiff(info.getValue() as string),
      },
    ],
    []
  );

  const table = useReactTable<Player>({
    data: players,
    columns,
    state: {
      globalFilter,
    },
    onGlobalFilterChange: setGlobalFilter,
    getCoreRowModel: getCoreRowModel(),
    getFilteredRowModel: getFilteredRowModel(),
    getPaginationRowModel: getPaginationRowModel(),
  });

  if (isLoading) {
    return (
      <div className="overflow-x-auto w-full">
        <table className="min-w-full divide-y-8 divide-[#181a2a]">
          <thead>
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Avatar
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Name
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Email
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Total Score
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Current Round
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                Last Active
              </th>
            </tr>
          </thead>
          <tbody className="bg-[#242A43] divide-y-8 divide-[#181a2a]">
            {Array.from({ length: 10 }).map((_, i) => (
              <SkeletonRow key={i} />
            ))}
          </tbody>
        </table>
      </div>
    );
  }

  return (
    <div>
      {/* Search Bar */}
      <div className="flex flex-col md:flex-row items-end justify-end gap-4 mb-6">
        <div className="w-full lg:w-1/4">
          <Input
            size="large"
            prefix={
              <BsSearch
                style={{ color: "rgba(255,255,255,255)", marginRight: "8px" }}
              />
            }
            placeholder="Search..."
            value={globalFilter}
            onChange={(e) => setGlobalFilter(e.target.value)}
            className="custom-input !w-full !bg-[#242A43] !border-none !text-white placeholder:!text-white/50"
            style={{ height: "50px" }}
          />
        </div>
      </div>

      {/* Table */}
      <div className="overflow-x-auto w-full">
        <table className="min-w-full divide-y-8 divide-[#181a2a]">
          <thead>
            {table.getHeaderGroups().map((headerGroup) => (
              <tr key={headerGroup.id}>
                {headerGroup.headers.map((header) => (
                  <th
                    key={header.id}
                    className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider whitespace-nowrap"
                  >
                    {flexRender(
                      header.column.columnDef.header,
                      header.getContext()
                    )}
                  </th>
                ))}
              </tr>
            ))}
          </thead>
          <tbody className="bg-[#242A43] divide-y-8 divide-[#181a2a]">
            {table.getRowModel().rows.map((row) => (
              <tr key={row.id} className="text-white">
                {row.getVisibleCells().map((cell) => (
                  <td
                    key={cell.id}
                    className="px-4 py-4 whitespace-nowrap text-sm"
                  >
                    {flexRender(cell.column.columnDef.cell, cell.getContext())}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Pagination Controls */}
      <div className="sticky bottom-0 bg-[#181a2a] py-4 z-10">
        <div className="flex max-md:flex-col justify-between gap-4 mt-4 text-white">
          <div className="text-sm">
            Showing {table.getRowModel().rows.length.toLocaleString()} of{" "}
            {table.getFilteredRowModel().rows.length.toLocaleString()} rows
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <button
              onClick={() => table.setPageIndex(0)}
              disabled={!table.getCanPreviousPage()}
              title="First page"
              className="p-2 bg-[#181a2a] rounded-full hover:bg-[#2c314c] disabled:opacity-30"
            >
              <FiChevronsLeft size={18} />
            </button>
            <button
              onClick={() => table.previousPage()}
              disabled={!table.getCanPreviousPage()}
              title="Previous page"
              className="p-2 bg-[#181a2a] rounded-full hover:bg-[#2c314c] disabled:opacity-30"
            >
              <FiChevronLeft size={18} />
            </button>

            <span className="text-sm">
              Page{" "}
              <strong>
                {table.getState().pagination.pageIndex + 1} of{" "}
                {table.getPageCount().toLocaleString()}
              </strong>
            </span>

            <button
              onClick={() => table.nextPage()}
              disabled={!table.getCanNextPage()}
              title="Next page"
              className="p-2 bg-[#181a2a] rounded-full hover:bg-[#2c314c] disabled:opacity-30"
            >
              <FiChevronRight size={18} />
            </button>
            <button
              onClick={() => table.setPageIndex(table.getPageCount() - 1)}
              disabled={!table.getCanNextPage()}
              title="Last page"
              className="p-2 bg-[#181a2a] rounded-full hover:bg-[#2c314c] disabled:opacity-30"
            >
              <FiChevronsRight size={18} />
            </button>

            <span className="flex items-center gap-2 ml-4 text-sm">
              | Go to page:
              <input
                type="number"
                min={1}
                defaultValue={table.getState().pagination.pageIndex + 1}
                onChange={(e) => {
                  const page = e.target.value ? Number(e.target.value) - 1 : 0;
                  table.setPageIndex(page);
                }}
                className="w-16 bg-[#181a2a] text-white px-2 py-1 rounded border-none"
              />
            </span>

            <select
              value={table.getState().pagination.pageSize}
              onChange={(e) => {
                table.setPageSize(Number(e.target.value));
              }}
              className="ml-2 bg-[#181a2a] text-white p-1 rounded"
              title="Rows per page"
            >
              {[10, 20, 30, 40, 50].map((pageSize) => (
                <option key={pageSize} value={pageSize}>
                  Show {pageSize}
                </option>
              ))}
            </select>
          </div>
        </div>
      </div>
    </div>
  );
};

export default PlayersList;
