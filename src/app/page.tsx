export default function HomePage() {
  return (
    <main className="flex min-h-screen items-center justify-center bg-slate-50 px-5 py-12 text-slate-900">
      <section
        aria-labelledby="site-title"
        className="w-full max-w-xl rounded-2xl border border-slate-200 bg-white p-8 shadow-sm sm:p-10"
      >
        <p className="text-sm font-semibold tracking-wide text-emerald-800">
          CLEARNEST
        </p>
        <h1 id="site-title" className="mt-4 text-3xl font-bold tracking-tight">
          Home services, coming soon
        </h1>
        <p className="mt-4 text-base leading-7 text-slate-600">
          Online bookings are currently unavailable while service details and
          availability are verified. No appointment or payment can be made on
          this site yet.
        </p>
      </section>
    </main>
  );
}
