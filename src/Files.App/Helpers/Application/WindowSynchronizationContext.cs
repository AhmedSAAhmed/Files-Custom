// Copyright (c) Files Community
// SPDX-License-Identifier: MPL-2.0

using Microsoft.UI.Dispatching;

namespace Files.App.Helpers
{
	/// <summary>
	/// Posts to the UI thread like <see cref="DispatcherQueueSynchronizationContext"/>, but drops work that runs after the main window is gone.
	/// </summary>
	/// <remarks>
	/// The dispatcher queue keeps draining after the window closes, so continuations of pending loads would otherwise touch destroyed XAML objects and crash.
	/// </remarks>
	internal sealed partial class WindowSynchronizationContext(DispatcherQueue dispatcherQueue) : SynchronizationContext
	{
		private readonly DispatcherQueueSynchronizationContext inner = new(dispatcherQueue);

		public override void Post(SendOrPostCallback d, object? state)
		{
			inner.Post(s =>
			{
				if (!App.IsWindowTeardownCompleted)
					d(s);
			}, state);
		}

		public override void Send(SendOrPostCallback d, object? state)
			=> inner.Send(d, state);

		public override SynchronizationContext CreateCopy()
			=> new WindowSynchronizationContext(dispatcherQueue);
	}
}
