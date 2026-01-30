import React from "react";
import { cva, VariantProps } from "class-variance-authority";
import { cn } from "../../utils/tailwind-merge";

const buttonVariants = cva(
  "h-15 px-4 w-full rounded-xl font-medium text-white transition-all duration-200 ease-in-out shadow-[0_4px_14px_0_rgba(0,118,255,0.39)] text-lg cursor-pointer",
  {
    variants: {
      variant: {
        primary: "bg-[#4f46e5] hover:bg-[#4f46e5] hover:shadow-lg",
        secondary: "bg-blue-100 text-blue-500 hover:bg-blue-200",
        destructive: "bg-red-500 hover:bg-red-500 hover:shadow-lg",
        transparent:
          "bg-transparent text-gray-700 hover:bg-blue-500 hover:text-white duration-300",
      },
      size: {
        default: "px-3 py-2",
        sm: "px-2.5 py-1.5",
        lg: "px-6 py-3.5",
        icon: "p-2.5",
      },
    },
    defaultVariants: {
      variant: "primary",
      size: "default",
    },
  }
);

interface ButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement>,
    VariantProps<typeof buttonVariants> {
  onClick?: () => void;
}

const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, size, variant, ...props }, ref) => {
    return (
      <button
        ref={ref}
        className={cn(buttonVariants({ variant, size, className }))}
        {...props}
      />
    );
  }
);

Button.displayName = "Button";

export default Button;